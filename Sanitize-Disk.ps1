# ============================================================
#  Sanitize-Disk.ps1
#  Bezpieczna sanityzacja i diagnostyka nosnikow danych.
#  Weryfikacja parametrow SMART, czyszczenie partycji, pelne
#  szyfrowanie BitLocker (Full Disk Encryption) oraz
#  kryptograficzne niszczenie danych (NIST SP 800-88 Crypto-Shredding).
#
#  Uzycie (lista dostepnych dyskow niesystemowych):
#    .\Sanitize-Disk.ps1 -List
#
#  Uzycie (sprawdzenie stanu zdrowia i SMART):
#    .\Sanitize-Disk.ps1 -DriveLetter E -CheckOnly
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -CheckOnly
#
#  Uzycie (usuniecie wszystkich partycji z dysku - stan RAW):
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -ClearPartitionsOnly
#
#  Uzycie (przygotowanie dysku bez partycji / RAW):
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -InitAndMount -FileSystem NTFS -Label "Nowy"
#
#  Uzycie (skan powierzchni tylko do odczytu - wykrywanie stref bledow):
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -SurfaceScan
#
#  Uzycie (naprawa woluminu chkdsk /r - bez kasowania danych):
#    .\Sanitize-Disk.ps1 -DriveLetter E -RepairVolume
#
#  Uzycie (pelne zerowanie dysku w celu realokacji sektorow):
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -ZeroFill -Force
#
#  Uzycie (partycjonowanie z ominieciem uszkodzonego poczatku/konca):
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -IsolatePartition -SkipStartGB 100 -SkipEndGB 0 -Force
#
#  Uzycie (pelny proces Crypto-Shredding):
#    .\Sanitize-Disk.ps1 -DriveLetter E
#    .\Sanitize-Disk.ps1 -DiskNumber 1 -ClearPartitionsFirst -FileSystem exFAT -Label "DyskUSB" -Force
# ============================================================

[CmdletBinding(DefaultParameterSetName = 'SanitizeLetter')]
param (
    [Parameter(ParameterSetName = 'SanitizeLetter', Mandatory = $true, Position = 0)]
    [Parameter(ParameterSetName = 'CheckLetter', Mandatory = $true, Position = 0)]
    [Parameter(ParameterSetName = 'RepairLetter', Mandatory = $true, Position = 0)]
    [string]$DriveLetter,

    [Parameter(ParameterSetName = 'SanitizeDisk', Mandatory = $true)]
    [Parameter(ParameterSetName = 'CheckDisk', Mandatory = $true)]
    [Parameter(ParameterSetName = 'ClearPartitions', Mandatory = $true)]
    [Parameter(ParameterSetName = 'InitMount', Mandatory = $true)]
    [Parameter(ParameterSetName = 'SurfaceScanDisk', Mandatory = $true)]
    [Parameter(ParameterSetName = 'ZeroFillDisk', Mandatory = $true)]
    [Parameter(ParameterSetName = 'IsolateDisk', Mandatory = $true)]
    [int]$DiskNumber = -1,

    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$List,

    [Parameter(ParameterSetName = 'CheckLetter', Mandatory = $true)]
    [Parameter(ParameterSetName = 'CheckDisk', Mandatory = $true)]
    [switch]$CheckOnly,

    [Parameter(ParameterSetName = 'ClearPartitions', Mandatory = $true)]
    [switch]$ClearPartitionsOnly,

    [Parameter(ParameterSetName = 'InitMount', Mandatory = $true)]
    [switch]$InitAndMount,

    [Parameter(ParameterSetName = 'SurfaceScanDisk', Mandatory = $true)]
    [switch]$SurfaceScan,

    [Parameter(ParameterSetName = 'RepairLetter', Mandatory = $true)]
    [switch]$RepairVolume,

    [Parameter(ParameterSetName = 'ZeroFillDisk', Mandatory = $true)]
    [switch]$ZeroFill,

    [Parameter(ParameterSetName = 'IsolateDisk', Mandatory = $true)]
    [switch]$IsolatePartition,

    [Parameter(ParameterSetName = 'IsolateDisk')]
    [double]$SkipStartGB = 0,

    [Parameter(ParameterSetName = 'IsolateDisk')]
    [double]$SkipEndGB = 0,

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [switch]$ClearPartitionsFirst,

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [switch]$UsedSpaceOnly,

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [Parameter(ParameterSetName = 'ZeroFillDisk')]
    [switch]$NoFormat,

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [Parameter(ParameterSetName = 'InitMount')]
    [Parameter(ParameterSetName = 'ZeroFillDisk')]
    [Parameter(ParameterSetName = 'IsolateDisk')]
    [ValidateSet('NTFS', 'exFAT', 'FAT32')]
    [string]$FileSystem = 'NTFS',

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [Parameter(ParameterSetName = 'InitMount')]
    [Parameter(ParameterSetName = 'ZeroFillDisk')]
    [Parameter(ParameterSetName = 'IsolateDisk')]
    [string]$Label = 'Tested',

    [Parameter(ParameterSetName = 'SanitizeLetter')]
    [Parameter(ParameterSetName = 'SanitizeDisk')]
    [Parameter(ParameterSetName = 'ClearPartitions')]
    [Parameter(ParameterSetName = 'InitMount')]
    [Parameter(ParameterSetName = 'ZeroFillDisk')]
    [Parameter(ParameterSetName = 'IsolateDisk')]
    [switch]$Force
)

@('Mount-OrInitializeDisk', 'Clear-StorageDisk', 'Start-BitLockerCryptoShred', 'Get-StorageDriveInventory', 'Get-StorageDriveHierarchy', 'Get-DiskHealthReport', 'Test-DiskSurfaceRead', 'Start-DiskZeroFill', 'Repair-StorageVolumeSectors', 'New-DiskPartitionWithOffset') | ForEach-Object {
    Remove-Item "function:global:$_" -Force -ErrorAction SilentlyContinue
    Remove-Item "function:script:$_" -Force -ErrorAction SilentlyContinue
    Remove-Item "function:$_" -Force -ErrorAction SilentlyContinue
}
Remove-Module ToolboxEngine -Force -ErrorAction SilentlyContinue

$enginePsm1 = Join-Path $PSScriptRoot "ToolboxEngine.psm1"
$enginePsd1 = Join-Path $PSScriptRoot "ToolboxEngine.psd1"
Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction SilentlyContinue
if (Test-Path $enginePsm1) {
    Import-Module $enginePsm1 -DisableNameChecking -Force -Global
} elseif (Test-Path $enginePsd1) {
    Import-Module $enginePsd1 -DisableNameChecking -Force -Global
}

function Write-Info ($msg) { Write-Host "  >> $msg" -ForegroundColor Cyan }
function Write-Ok   ($msg) { Write-Host "  OK $msg" -ForegroundColor Green }
function Write-Warn ($msg) { Write-Host "  !! $msg" -ForegroundColor Yellow }
function Write-Err  ($msg) { Write-Host "  XX $msg" -ForegroundColor Red }

$logHandler = {
    param($msg, $type)
    switch ($type) {
        "OK"    { Write-Ok $msg }
        "WARN"  { Write-Warn $msg }
        "ERROR" { Write-Err $msg }
        Default { Write-Info $msg }
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Sanityzacja i Diagnostyka Dyskow     " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-IsAdmin)) {
    Write-Warn "Uwaga: Skrypt nie zostal uruchomiony jako Administrator."
    Write-Warn "Operacje BitLocker, odczyt SMART, czyszczenie partycji oraz formatowanie wymagaja podniesionych uprawnien."
    Write-Host ""
}

# Tryb 1: Wypisanie dyskow
if ($List) {
    Write-Info "Wyszukiwanie dostepnych dyskow niesystemowych (struktura hierarchiczna)..."
    $hierarchy = Get-StorageDriveHierarchy
    if (-not $hierarchy -or $hierarchy.Count -eq 0) {
        Write-Warn "Nie znaleziono zadnych dodatkowych dyskow niesystemowych."
        Write-Info "Wszystkie wykryte partycje naleza do dysku systemowego ($env:SystemDrive) lub sa nosnikami tylko do odczytu."
        exit 0
    }

    Write-Host ""
    Write-Host "HIERARCHIA DYSKOW FIZYCZNYCH I PARTYCJI NIESYSTEMOWYCH:" -ForegroundColor Yellow
    Write-Host "----------------------------------------------------------------------------------" -ForegroundColor DarkGray
    foreach ($disk in $hierarchy) {
        $zeroNote = if ($disk.IsZeroSize) { " [Czytnik pusty / brak nosnika]" } else { "" }
        Write-Host ("[Dysk " + $disk.DiskNumber + "] " + $disk.Model + " (" + $disk.SizeGB + " GB, " + $disk.BusType + ", " + $disk.PartitionStyle + ", Stan: " + $disk.HealthStatus + ")" + $zeroNote) -ForegroundColor Cyan
        if ($disk.IsZeroSize) {
            Write-Host "   \-- (Brak karty w slocie czytnika)" -ForegroundColor DarkGray
        } elseif (-not $disk.Partitions -or $disk.Partitions.Count -eq 0) {
            Write-Host "   \-- (Dysk surowy RAW - brak istniejacych partycji)" -ForegroundColor Yellow
        } else {
            for ($i = 0; $i -lt $disk.Partitions.Count; $i++) {
                $p = $disk.Partitions[$i]
                $isLast = ($i -eq ($disk.Partitions.Count - 1))
                $prefix = if ($isLast) { "   \-- " } else { "   |-- " }
                $letterStr = if ($p.DriveLetter) { $p.DriveLetter } else { "[Brak litery]" }
                $blStr = if ($p.BitLockerStatus -ne "Niezbadany") { ", BitLocker: " + $p.BitLockerStatus } else { "" }
                Write-Host ($prefix + "Partycja " + $p.PartitionNumber + ": " + $letterStr + " [" + $p.Label + "] (" + $p.SizeGB + " GB, " + $p.FileSystem + ", Wolne: " + $p.FreeGB + " GB" + $blStr + ")") -ForegroundColor Green
            }
        }
    }
    Write-Host "----------------------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""
    exit 0
}

# Identyfikacja dysku fizycznego i litery
$resolvedDiskNum = $null
$mountPoint = ""
$sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()

if ($DiskNumber -ge 0) {
    $resolvedDiskNum = $DiskNumber
}

if ($DriveLetter) {
    $dl = $DriveLetter.TrimEnd(':').ToUpper()
    $mountPoint = "$dl`:"

    if ($dl -eq $sysDrive) {
        Write-Err "KRYTYCZNA BLOKADA SECOPS: Dysk $mountPoint jest dyskiem systemowym Windows!"
        Write-Err "Operacje niszczenia na dysku systemowym sa calkowicie zablokowane."
        exit 1
    }

    if ($resolvedDiskNum -eq $null) {
        try {
            $part = Get-Partition -DriveLetter $dl -ErrorAction SilentlyContinue
            if ($part) { $resolvedDiskNum = [int]$part.DiskNumber }
        } catch {}
    }
}

# Weryfikacja czy wskazany DiskNumber nie jest dyskiem systemowym
if ($resolvedDiskNum -ne $null) {
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}

    if ($sysDiskIndices.Contains($resolvedDiskNum)) {
        Write-Err "KRYTYCZNA BLOKADA SECOPS: Dysk fizyczny $resolvedDiskNum zawiera partycje systemowa ($sysDrive`:)."
        Write-Err "Operacje modyfikacji lub niszczenia na dysku systemowym sa bezwzglednie zablokowane!"
        exit 1
    }
}

# Tryb 2: Diagnostyka SMART
if ($CheckOnly) {
    Write-Info "Pobieranie raportu diagnostycznego dla nosnika..."
    try {
        $report = if ($resolvedDiskNum -ne $null) {
            Get-DiskHealthReport -DiskNumber $resolvedDiskNum
        } else {
            Get-DiskHealthReport -DriveLetter $mountPoint
        }
        Write-Host ""
        Write-Host "--- RAPORT ZDROWIA I DIAGNOSTYKI DYSKU ---" -ForegroundColor Green
        $report | Format-List
    } catch {
        Write-Err "Nie udalo sie pobrac raportu: $_"
        exit 1
    }
    exit 0
}

# Tryb 3: Usuniecie wszystkich partycji (ClearPartitionsOnly)
if ($ClearPartitionsOnly) {
    if ($resolvedDiskNum -eq $null) {
        Write-Err "Wymagane jest wskazanie numeru dysku (-DiskNumber) lub woluminu (-DriveLetter)."
        exit 1
    }

    Write-Warn "Zadanie: Usuniecie WSZYSTKICH partycji z dysku fizycznego $resolvedDiskNum."
    if ($resolvedDiskNum -ne $null) {
    $checkDisk = Get-Disk -Number $resolvedDiskNum -ErrorAction SilentlyContinue
    if ($checkDisk -and ($checkDisk.Size -le 0 -or $checkDisk.OperationalStatus -eq 'No Media')) {
        Write-Err "Blad nosnika: Dysk $resolvedDiskNum zglasza rozmiar 0 bajtow (brak karty w czytniku lub brak nosnika)."
        exit 1
    }
}

if (-not $Force) {
        Write-Host "OSTRZEZENIE SECOPS: Wszystkie dane, partycje i tablica partycji na dysku $resolvedDiskNum zostana zniszczone!" -ForegroundColor Red
        $confirm = Read-Host "Wpisz 'TAK' aby potwierdzic usuniecie partycji"
        if ($confirm -ne "TAK") {
            Write-Warn "Operacja zostala anulowana przez uzytkownika."
            exit 0
        }
    }

    $clearRes = Clear-StorageDisk -DiskNumber $resolvedDiskNum -RemoveData -LogCallback $logHandler
    if ($clearRes) {
        Write-Ok "Dysk fizyczny $resolvedDiskNum zostal pomyslnie wyczyszczony ze wszystkich partycji (RAW)."
        exit 0
    } else {
        Write-Err "Operacja czyszczenia partycji zakonczona bledem."
        exit 1
    }
}

# Tryb 4: Inicjalizacja i montowanie (InitAndMount)
if ($InitAndMount) {
    if ($resolvedDiskNum -eq $null) {
        Write-Err "Wymagane jest wskazanie numeru dysku (-DiskNumber)."
        exit 1
    }

    Write-Info "Przygotowywanie dysku $resolvedDiskNum (Format: $FileSystem, Etykieta: '$Label')..."
    $newLetter = ToolboxEngine\Mount-OrInitializeDisk -DiskNumber $resolvedDiskNum -FileSystem $FileSystem -Label $Label -LogCallback $logHandler
    if ($newLetter) {
        Write-Ok "Dysk $resolvedDiskNum zostal pomyslnie przygotowany z litera $newLetter."
        exit 0
    } else {
        Write-Err "Nie udalo sie zainicjalizowac dysku $resolvedDiskNum."
        exit 1
    }
}

# Tryb 4a: Skan powierzchni tylko do odczytu
if ($SurfaceScan) {
    $progHandler = {
        param($percent, $status)
        Write-Progress -Activity "Skan powierzchni Dysku $resolvedDiskNum" -Status $status -PercentComplete ([int][Math]::Min(100, [Math]::Max(0, $percent)))
    }
    $scanRes = ToolboxEngine\Test-DiskSurfaceRead -DiskNumber $resolvedDiskNum -ProgressCallback $progHandler -LogCallback $logHandler
    Write-Progress -Activity "Skan powierzchni Dysku $resolvedDiskNum" -Completed
    if ($scanRes -and $scanRes.Completed) { exit 0 } else { exit 1 }
}

# Tryb 4b: Naprawa woluminu (chkdsk /r)
if ($RepairVolume) {
    $progHandler = {
        param($percent, $status)
        Write-Progress -Activity "Naprawa woluminu $mountPoint (chkdsk /r)" -Status $status -PercentComplete ([int][Math]::Min(100, [Math]::Max(0, $percent)))
    }
    $ok = ToolboxEngine\Repair-StorageVolumeSectors -DriveLetter $mountPoint -ProgressCallback $progHandler -LogCallback $logHandler
    Write-Progress -Activity "Naprawa woluminu $mountPoint (chkdsk /r)" -Completed
    if ($ok) { exit 0 } else { exit 1 }
}

# Tryb 4c: Pelne zerowanie dysku (wymuszenie realokacji sektorow)
if ($ZeroFill) {
    if (-not $Force) {
        Write-Host "OSTRZEZENIE SECOPS: Zerowanie bezpowrotnie usunie wszystkie dane z Dysku $resolvedDiskNum!" -ForegroundColor Red
        $confirm = Read-Host "Wpisz 'TAK' aby potwierdzic pelne zerowanie"
        if ($confirm -ne "TAK") { Write-Warn "Anulowano."; exit 0 }
    }
    $progHandler = {
        param($percent, $status)
        Write-Progress -Activity "Zerowanie Dysku $resolvedDiskNum" -Status $status -PercentComplete ([int][Math]::Min(100, [Math]::Max(0, $percent)))
    }
    $ok = ToolboxEngine\Start-DiskZeroFill -DiskNumber $resolvedDiskNum -FormatAfter:(-not $NoFormat) -FileSystem $FileSystem -NewVolumeLabel $Label -ProgressCallback $progHandler -LogCallback $logHandler
    Write-Progress -Activity "Zerowanie Dysku $resolvedDiskNum" -Completed
    if ($ok) { exit 0 } else { exit 1 }
}

# Tryb 4d: Partycjonowanie z przesunieciem stref brzegowych
if ($IsolatePartition) {
    if (-not $Force) {
        Write-Host "OSTRZEZENIE SECOPS: Operacja usunie partycje na Dysku $resolvedDiskNum i utworzy partycje pomijajac poczatek=$SkipStartGB GB, koniec=$SkipEndGB GB." -ForegroundColor Red
        $confirm = Read-Host "Wpisz 'TAK' aby potwierdzic"
        if ($confirm -ne "TAK") { Write-Warn "Anulowano."; exit 0 }
    }
    $newDl = ToolboxEngine\New-DiskPartitionWithOffset -DiskNumber $resolvedDiskNum -SkipStartGB $SkipStartGB -SkipEndGB $SkipEndGB -FileSystem $FileSystem -Label $Label -LogCallback $logHandler
    if ($newDl) { exit 0 } else { exit 1 }
}

# Tryb 5: Procedura Sanityzacji (Crypto-Shredding)
Write-Info "Przygotowanie do procedury Crypto-Shredding..."
if ($resolvedDiskNum -ne $null) {
    try {
        $report = ToolboxEngine\Get-DiskHealthReport -DiskNumber $resolvedDiskNum
        Write-Info "Model nosnika       : $($report.Model) ($($report.BusType), $($report.MediaType))"
        Write-Info "Rozmiar fizyczny    : $($report.SizeGB) GB"
        Write-Info "Stan zdrowia SMART  : $($report.HealthStatus) ($($report.OperationalStatus))"
    } catch {}
}

$fullDisk = (-not $UsedSpaceOnly)
$formatAfter = (-not $NoFormat)

Write-Info "Tryb szyfrowania    : $(if ($fullDisk) { 'Pelny dysk (Full Disk Encryption - 100% sektorow)' } else { 'Tylko zajete miejsce' })"
Write-Info "Crypto-Shred Format : $(if ($formatAfter) { "Formatowanie po zakonczeniu ($FileSystem, Etykieta: '$Label')" } else { 'Brak (Pozostawienie zaszyfrowanego woluminu)' })"
Write-Info "Usun partycje wczesniej : $(if ($ClearPartitionsFirst) { 'TAK' } else { 'NIE' })"
Write-Host ""

if ($resolvedDiskNum -ne $null) {
    $checkDisk = Get-Disk -Number $resolvedDiskNum -ErrorAction SilentlyContinue
    if ($checkDisk -and ($checkDisk.Size -le 0 -or $checkDisk.OperationalStatus -eq 'No Media')) {
        Write-Err "Blad nosnika: Dysk $resolvedDiskNum zglasza rozmiar 0 bajtow (brak karty w czytniku lub brak nosnika)."
        exit 1
    }
}

if (-not $Force) {
    $targetDesc = if ($mountPoint) { $mountPoint } else { "Dysk fizyczny $resolvedDiskNum" }
    Write-Host "OSTRZEZENIE SECOPS: Ta operacja calkowicie zniszczy wszystkie dane na nosniku $targetDesc." -ForegroundColor Red
    $confirm = Read-Host "Czy na pewno chcesz kontynuowac? Wpisz 'TAK' aby potwierdzic"
    if ($confirm -ne "TAK") {
        Write-Warn "Operacja zostala anulowana przez uzytkownika."
        exit 0
    }
}

# Krok 5a: Jesli wybrano usuniecie partycji przed szyfrowaniem
if ($ClearPartitionsFirst -and $resolvedDiskNum -ne $null) {
    Write-Info "Usuwanie wszystkich partycji z dysku fizycznego $resolvedDiskNum przed szyfrowaniem..."
    $clearRes = ToolboxEngine\Clear-StorageDisk -DiskNumber $resolvedDiskNum -RemoveData -LogCallback $logHandler
    if (-not $clearRes) {
        Write-Err "Nie udalo sie wyczyscic partycji dysku. Przerywanie."
        exit 1
    }
    $mountPoint = ""
}

# Krok 5b: Jesli brak punktu montowania (dysk RAW lub bez litery), przygotuj swiezy wolumin
if (-not $mountPoint -or $mountPoint -match '^\(Dysk') {
    if ($resolvedDiskNum -eq $null) {
        Write-Err "Brak litery dysku i nie udalo sie ustalic numeru dysku fizycznego."
        exit 1
    }
    Write-Info "Tworzenie partycji i montowanie litery dla dysku $resolvedDiskNum..."
    $prepLetter = ToolboxEngine\Mount-OrInitializeDisk -DiskNumber $resolvedDiskNum -FileSystem $FileSystem -Label $Label -LogCallback $logHandler
    if (-not $prepLetter) {
        Write-Err "Nie udalo sie przygotowac woluminu do procedury BitLocker."
        exit 1
    }
    $mountPoint = $prepLetter
}

Write-Info "Rozpoczynanie procedury na woluminie $mountPoint..."

$progHandler = {
    param($percent, $status)
    Write-Progress -Activity "Crypto-Shredding BitLocker [$mountPoint]" -Status $status -PercentComplete $percent
}

$result = ToolboxEngine\Start-BitLockerCryptoShred -DriveLetter $mountPoint `
                                    -FullDisk $fullDisk `
                                    -FormatAfter $formatAfter `
                                    -FileSystem $FileSystem `
                                    -NewVolumeLabel $Label `
                                    -ProgressCallback $progHandler `
                                    -LogCallback $logHandler

Write-Progress -Activity "Crypto-Shredding BitLocker [$mountPoint]" -Completed

Write-Host ""
if ($result) {
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "   Sanityzacja zakonczona pomyslnie!    " -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    exit 0
} else {
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "   Wystapil blad podczas sanityzacji    " -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    exit 1
}
