# ============================================================
# ToolboxEngine.psm1
# Centralny modul logiki biznesowej, bezpieczenstwa i automatyzacji
# dla pakietu narzedziowego Toolbox.
# ============================================================

# Ladowanie zaleznosci systemowych
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

# Klasa C# do bezposredniej, niskopoziomowej rejestracji ekranu
# Eliminuje bledy gdigrab (error 5) w sesjach RDP oraz pulpitach wirtualnych.
Add-Type @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Diagnostics;
using System.Threading;
using System.Runtime.InteropServices;

namespace ToolboxEngine {
    public class ScreenRecorder {
        [StructLayout(LayoutKind.Sequential)]
        struct POINT { public int x; public int y; }
        [StructLayout(LayoutKind.Sequential)]
        struct CURSORINFO {
            public int cbSize;
            public int flags;
            public IntPtr hCursor;
            public POINT ptScreenPos;
        }
        const int CURSOR_SHOWING = 0x00000001;
        const int SRCCOPY = 0x00CC0020;

        [DllImport("user32.dll")]
        static extern bool GetCursorInfo(out CURSORINFO pci);
        [DllImport("user32.dll")]
        static extern bool DrawIcon(IntPtr hDC, int X, int Y, IntPtr hIcon);
        [DllImport("user32.dll")]
        static extern IntPtr GetDC(IntPtr hWnd);
        [DllImport("user32.dll")]
        static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);
        [DllImport("gdi32.dll")]
        static extern bool BitBlt(IntPtr hObject, int nXDest, int nYDest, int nWidth, int nHeight, IntPtr hObjectSource, int nXSrc, int nYSrc, int dwRop);
        [DllImport("user32.dll", SetLastError = true)]
        static extern IntPtr OpenInputDesktop(uint dwFlags, bool fInherit, uint dwDesiredAccess);
        [DllImport("user32.dll", SetLastError = true)]
        static extern bool SetThreadDesktop(IntPtr hDesktop);
        [DllImport("user32.dll", SetLastError = true)]
        static extern bool CloseDesktop(IntPtr hDesktop);

        public static volatile bool IsRecording = false;
        private static Thread _recordThread = null;
        private static Process _ffmpegProc = null;
        private static string _lastError = "";

        public static string GetLastError() { return _lastError; }

        public static bool StartRecording(string ffmpegPath, string outPath, int x, int y, int width, int height, int fps, bool drawMouse, int durationSec) {
            _lastError = "";
            IsRecording = true;

            if (x < 0) x = 0;
            if (y < 0) y = 0;

            int w = width - (width % 2);
            int h = height - (height % 2);
            if (w <= 0) w = 640;
            if (h <= 0) h = 480;

            int frameDelayMs = 1000 / fps;

            ManualResetEvent startedEvent = new ManualResetEvent(false);
            bool success = true;

            _recordThread = new Thread(() => {
                IntPtr hDesk = OpenInputDesktop(0, false, 0x01FF);
                if (hDesk != IntPtr.Zero) SetThreadDesktop(hDesk);

                try {
                    ProcessStartInfo psi = new ProcessStartInfo();
                    psi.FileName = ffmpegPath;
                    psi.Arguments = string.Format("-f rawvideo -pix_fmt bgr24 -s {0}x{1} -r {2} -i - -c:v libx264 -preset ultrafast -pix_fmt yuv420p -y \"{3}\"", w, h, fps, outPath);
                    psi.UseShellExecute = false;
                    psi.RedirectStandardInput = true;
                    psi.RedirectStandardError = true;
                    psi.CreateNoWindow = true;

                    _ffmpegProc = Process.Start(psi);
                    startedEvent.Set();

                    using (Bitmap bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb)) {
                        using (Graphics g = Graphics.FromImage(bmp)) {
                            IntPtr destHdc = g.GetHdc();
                            IntPtr srcHdc = GetDC(IntPtr.Zero);
                            byte[] buffer = new byte[w * h * 3];

                            Stopwatch totalSw = Stopwatch.StartNew();

                            while (IsRecording) {
                                Stopwatch frameSw = Stopwatch.StartNew();
                                BitBlt(destHdc, 0, 0, w, h, srcHdc, x, y, SRCCOPY);

                                if (drawMouse) {
                                    CURSORINFO pci;
                                    pci.cbSize = Marshal.SizeOf(typeof(CURSORINFO));
                                    if (GetCursorInfo(out pci) && pci.flags == CURSOR_SHOWING) {
                                        int mx = pci.ptScreenPos.x - x;
                                        int my = pci.ptScreenPos.y - y;
                                        if (mx >= 0 && mx < w && my >= 0 && my < h) {
                                            DrawIcon(destHdc, mx, my, pci.hCursor);
                                        }
                                    }
                                }

                                BitmapData bd = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
                                Marshal.Copy(bd.Scan0, buffer, 0, buffer.Length);
                                bmp.UnlockBits(bd);

                                _ffmpegProc.StandardInput.BaseStream.Write(buffer, 0, buffer.Length);

                                if (durationSec > 0 && totalSw.Elapsed.TotalSeconds >= durationSec) {
                                    break;
                                }

                                frameSw.Stop();
                                int sleepTime = frameDelayMs - (int)frameSw.ElapsedMilliseconds;
                                if (sleepTime > 0) Thread.Sleep(sleepTime);
                            }

                            ReleaseDC(IntPtr.Zero, srcHdc);
                            g.ReleaseHdc(destHdc);
                        }
                    }

                    _ffmpegProc.StandardInput.BaseStream.Flush();
                    _ffmpegProc.StandardInput.BaseStream.Close();
                    _ffmpegProc.StandardError.ReadToEnd();
                    _ffmpegProc.WaitForExit(10000);
                } catch (Exception ex) {
                    _lastError = ex.Message;
                    success = false;
                } finally {
                    IsRecording = false;
                    startedEvent.Set();
                    if (hDesk != IntPtr.Zero) CloseDesktop(hDesk);
                }
            });

            _recordThread.SetApartmentState(ApartmentState.STA);
            _recordThread.Start();
            startedEvent.WaitOne(3000);

            if (durationSec > 0 && success) {
                _recordThread.Join();
                return _ffmpegProc != null && _ffmpegProc.ExitCode == 0;
            }

            return success;
        }

        public static bool StopRecording() {
            IsRecording = false;
            if (_recordThread != null && _recordThread.IsAlive) {
                _recordThread.Join(15000);
            }
            return _ffmpegProc != null && _ffmpegProc.ExitCode == 0;
        }
    }
}
"@ -ReferencedAssemblies System.Drawing

if (-not ([System.Management.Automation.PSTypeName]'ToolboxEngine.RawDiskIO').Type) {
Add-Type @"
using System;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

namespace ToolboxEngine {
    public static class RawDiskIO {
        private const uint GENERIC_READ = 0x80000000;
        private const uint GENERIC_WRITE = 0x40000000;
        private const uint FILE_SHARE_READ = 0x00000001;
        private const uint FILE_SHARE_WRITE = 0x00000002;
        private const uint OPEN_EXISTING = 3;
        private const uint FILE_FLAG_NO_BUFFERING = 0x20000000;
        private const uint FILE_FLAG_WRITE_THROUGH = 0x80000000;
        private const uint MEM_COMMIT = 0x1000;
        private const uint MEM_RESERVE = 0x2000;
        private const uint MEM_RELEASE = 0x8000;
        private const uint PAGE_READWRITE = 0x04;

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        private static extern SafeFileHandle CreateFileW(string lpFileName, uint dwDesiredAccess, uint dwShareMode, IntPtr lpSecurityAttributes, uint dwCreationDisposition, uint dwFlagsAndAttributes, IntPtr hTemplateFile);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool SetFilePointerEx(SafeFileHandle hFile, long liDistanceToMove, out long lpNewFilePointer, uint dwMoveMethod);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool ReadFile(SafeFileHandle hFile, IntPtr lpBuffer, uint nNumberOfBytesToRead, out uint lpNumberOfBytesRead, IntPtr lpOverlapped);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool WriteFile(SafeFileHandle hFile, IntPtr lpBuffer, uint nNumberOfBytesToWrite, out uint lpNumberOfBytesWritten, IntPtr lpOverlapped);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool FlushFileBuffers(SafeFileHandle hFile);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern IntPtr VirtualAlloc(IntPtr lpAddress, UIntPtr dwSize, uint flAllocationType, uint flProtect);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool VirtualFree(IntPtr lpAddress, UIntPtr dwSize, uint dwFreeType);

        public static volatile bool CancelRequested = false;

        public static SafeFileHandle OpenDevice(string path, bool writeAccess) {
            uint access = writeAccess ? (GENERIC_READ | GENERIC_WRITE) : GENERIC_READ;
            uint flags = writeAccess ? (FILE_FLAG_NO_BUFFERING | FILE_FLAG_WRITE_THROUGH) : FILE_FLAG_NO_BUFFERING;
            return CreateFileW(path, access, FILE_SHARE_READ | FILE_SHARE_WRITE, IntPtr.Zero, OPEN_EXISTING, flags, IntPtr.Zero);
        }

        public static IntPtr AllocAlignedBuffer(int size) {
            return VirtualAlloc(IntPtr.Zero, (UIntPtr)size, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE);
        }

        public static void FreeAlignedBuffer(IntPtr ptr) {
            if (ptr != IntPtr.Zero) VirtualFree(ptr, UIntPtr.Zero, MEM_RELEASE);
        }

        public static int ReadBlock(SafeFileHandle handle, long offset, IntPtr buffer, int length, out uint bytesRead) {
            bytesRead = 0;
            long newPos;
            if (!SetFilePointerEx(handle, offset, out newPos, 0)) return Marshal.GetLastWin32Error();
            if (!ReadFile(handle, buffer, (uint)length, out bytesRead, IntPtr.Zero)) return Marshal.GetLastWin32Error();
            return 0;
        }

        public static int WriteBlock(SafeFileHandle handle, long offset, IntPtr buffer, int length, out uint bytesWritten) {
            bytesWritten = 0;
            long newPos;
            if (!SetFilePointerEx(handle, offset, out newPos, 0)) return Marshal.GetLastWin32Error();
            if (!WriteFile(handle, buffer, (uint)length, out bytesWritten, IntPtr.Zero)) return Marshal.GetLastWin32Error();
            return 0;
        }

        public static void FlushDevice(SafeFileHandle handle) {
            FlushFileBuffers(handle);
        }
    }
}
"@
}

function Get-SystemDiskIndices {
    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}
    try {
        $cPart = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$sysDrive`:'" -ErrorAction SilentlyContinue
        if ($cPart) {
            $parts = Get-CimAssociatedInstance -InputObject $cPart -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
            foreach ($p in $parts) {
                $drives = Get-CimAssociatedInstance -InputObject $p -ResultClassName Win32_DiskDrive -ErrorAction SilentlyContinue
                foreach ($d in $drives) { [void]$sysDiskIndices.Add([int]$d.Index) }
            }
        }
    } catch {}
    return ,$sysDiskIndices
}

function Test-IsAdmin {
    [CmdletBinding()]
    param()
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Ensure-FFmpeg {
    [CmdletBinding()]
    param([scriptblock]$LogCallback = $null)

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
        return (Get-Command ffmpeg).Source
    }

    $wingetLink = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\ffmpeg.exe"
    if (Test-Path $wingetLink) {
        $env:PATH = "$([System.IO.Path]::GetDirectoryName($wingetLink));$env:PATH"
        return $wingetLink
    }

    & $log "Brak narzedzia ffmpeg w systemie. Proba instalacji pakietu Gyan.FFmpeg przez WinGet..." "WARN"
    if (Get-Command "winget" -ErrorAction SilentlyContinue) {
        $p = Start-Process -FilePath "winget.exe" -ArgumentList "install --id Gyan.FFmpeg --silent --accept-package-agreements --accept-source-agreements" -Wait -NoNewWindow -PassThru
        if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
            & $log "Pakiet ffmpeg zostal pomyslnie zainstalowany." "OK"
            return (Get-Command ffmpeg).Source
        }
        if (Test-Path $wingetLink) {
            $env:PATH = "$([System.IO.Path]::GetDirectoryName($wingetLink));$env:PATH"
            return $wingetLink
        }
    }

    & $log "Nie udalo sie automatycznie zainstalowac ffmpeg. Zainstaluj recznie: winget install Gyan.FFmpeg" "ERROR"
    return $null
}

function Ensure-YtDlp {
    [CmdletBinding()]
    param([scriptblock]$LogCallback = $null)

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    $pyUserScripts = Join-Path $env:APPDATA "Python\Python314\Scripts"
    if ((Test-Path $pyUserScripts) -and ($env:PATH -notlike "*$pyUserScripts*")) {
        $env:PATH = "$pyUserScripts;$env:PATH"
    }

    $localPath = Join-Path $env:USERPROFILE ".ytdlp\yt-dlp.exe"

    $candidates = [System.Collections.Generic.List[string]]::new()
    foreach ($pyCand in @(
        (Join-Path $pyUserScripts "yt-dlp.exe"),
        "C:\Python314\Scripts\yt-dlp.exe"
    )) {
        if ((Test-Path $pyCand) -and -not $candidates.Contains($pyCand)) { [void]$candidates.Add($pyCand) }
    }
    foreach ($cmd in (Get-Command "yt-dlp" -All -ErrorAction SilentlyContinue)) {
        if ($cmd.Source -and -not $candidates.Contains($cmd.Source)) { [void]$candidates.Add($cmd.Source) }
    }
    foreach ($extraPath in @($localPath, (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\yt-dlp.exe"))) {
        if ((Test-Path $extraPath) -and -not $candidates.Contains($extraPath)) { [void]$candidates.Add($extraPath) }
    }

    if ($candidates.Count -gt 0) {
        $bestPath = $candidates[0]
        $bestVer = ""
        foreach ($cand in $candidates) {
            try {
                $rawVer = & $cand --version 2>$null | Select-Object -First 1
                $ver = if ($rawVer) { "$rawVer".Trim() } else { "" }
                if ($ver -and $ver -gt $bestVer) {
                    $bestVer = $ver
                    $bestPath = $cand
                }
            } catch {}
        }
        return $bestPath
    }

    & $log "Narzędzie yt-dlp nie znalezione. Proba instalacji przez WinGet..." "INFO"
    if (Get-Command "winget" -ErrorAction SilentlyContinue) {
        Start-Process -FilePath "winget.exe" -ArgumentList "install --id yt-dlp.yt-dlp --silent --accept-package-agreements --accept-source-agreements" -Wait -NoNewWindow | Out-Null
        if (Get-Command "yt-dlp" -ErrorAction SilentlyContinue) {
            & $log "yt-dlp zainstalowany pomyslnie przez WinGet." "OK"
            return (Get-Command "yt-dlp").Source
        }
        if (Test-Path $wingetLink) {
            $env:PATH = "$([System.IO.Path]::GetDirectoryName($wingetLink));$env:PATH"
            return $wingetLink
        }
    }

    & $log "Pobieranie oficjalnego pliku yt-dlp.exe z GitHub Releases..." "INFO"
    try {
        $api = "https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest"
        $release = Invoke-RestMethod -Uri $api -UseBasicParsing
        $asset = $release.assets | Where-Object { $_.name -eq "yt-dlp.exe" } | Select-Object -First 1
        if (-not $asset) { throw "Brak binarki yt-dlp.exe w wydaniu." }

        $dir = [System.IO.Path]::GetDirectoryName($localPath)
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $localPath -UseBasicParsing
        & $log "yt-dlp zostal pomyslnie pobrany do $localPath." "OK"
        return $localPath
    } catch {
        & $log "Nie udalo sie pobrac yt-dlp: $_" "ERROR"
        return $null
    }
}

function Ensure-Nmap {
    [CmdletBinding()]
    param([scriptblock]$LogCallback = $null)

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    $candidates = @(
        "C:\Program Files (x86)\Nmap\nmap.exe",
        "C:\Program Files\Nmap\nmap.exe"
    )
    $cmd = Get-Command "nmap" -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source) { return $cmd.Source }
    foreach ($p in $candidates) {
        if (Test-Path $p) {
            $dir = [System.IO.Path]::GetDirectoryName($p)
            if ($env:PATH -notlike "*$dir*") { $env:PATH = "$dir;$env:PATH" }
            return $p
        }
    }

    & $log "Narzedzie Nmap nie znalezione. Proba instalacji przez WinGet (Insecure.Nmap)..." "INFO"
    if (Get-Command "winget" -ErrorAction SilentlyContinue) {
        $wgProc = Start-Process -FilePath "winget.exe" -ArgumentList "install --id Insecure.Nmap --silent --accept-package-agreements --accept-source-agreements" -Wait -NoNewWindow -PassThru
        if ($wgProc -and $wgProc.ExitCode -ne 0) {
            & $log "WinGet zakonczyl instalacje Nmap z kodem bledu: $($wgProc.ExitCode)" "WARN"
        }
        $cmdAfter = Get-Command "nmap" -ErrorAction SilentlyContinue
        if ($cmdAfter -and $cmdAfter.Source) {
            & $log "Nmap zainstalowany pomyslnie przez WinGet." "OK"
            return $cmdAfter.Source
        }
        foreach ($p in $candidates) {
            if (Test-Path $p) {
                $dir = [System.IO.Path]::GetDirectoryName($p)
                if ($env:PATH -notlike "*$dir*") { $env:PATH = "$dir;$env:PATH" }
                & $log "Nmap zainstalowany pomyslnie ($p)." "OK"
                return $p
            }
        }
    }

    & $log "Nie udalo sie znalezc ani zainstalowac Nmap. Zainstaluj recznie z https://nmap.org/download.html" "ERROR"
    return $null
}

function Resolve-OptimalEncoder {
    [CmdletBinding()]
    param(
        [string]$RequestedEncoder = "Auto",
        [string]$CodecChoice = "H.264"
    )

    if ($CodecChoice -match "copy") { return "copy" }
    $isHevc = ($CodecChoice -match "H.265|HEVC")

    $encoder = if ($isHevc) { "libx265" } else { "libx264" }

    if ($RequestedEncoder -match "Auto") {
        $gpus = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue
        $gpuNames = ($gpus.Name | Out-String).ToLower()

        if ($gpuNames -match 'nvidia|geforce|quadro|rtx|gtx') {
            $encoder = if ($isHevc) { "hevc_nvenc" } else { "h264_nvenc" }
        } elseif ($gpuNames -match 'intel.*(uhd|iris|hd graphics|arc)') {
            $encoder = if ($isHevc) { "hevc_qsv" } else { "h264_qsv" }
        } elseif ($gpuNames -match 'amd|radeon') {
            $encoder = if ($isHevc) { "hevc_amf" } else { "h264_amf" }
        } else {
            $encoder = if ($isHevc) { "libx265" } else { "libx264" }
        }
    } elseif ($RequestedEncoder -match "NVENC") {
        $encoder = if ($isHevc) { "hevc_nvenc" } else { "h264_nvenc" }
    } elseif ($RequestedEncoder -match "QuickSync|qsv") {
        $encoder = if ($isHevc) { "hevc_qsv" } else { "h264_qsv" }
    } elseif ($RequestedEncoder -match "AMF|amf") {
        $encoder = if ($isHevc) { "hevc_amf" } else { "h264_amf" }
    } else {
        $encoder = if ($isHevc) { "libx265" } else { "libx264" }
    }

    return $encoder
}

function Convert-MediaToMkv {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$InputPath,

        [Parameter(Mandatory = $false)]
        [string]$OutputPath,

        [string]$Encoder = "Auto",
        [string]$CodecChoice = "H.264",
        [switch]$DeleteOriginal,
        [scriptblock]$LogCallback = $null,
        [scriptblock]$ProgressCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) {
        & $log "Plik wejsciowy nie istnieje: $InputPath" "ERROR"
        return $false
    }

    $file = Get-Item -LiteralPath $InputPath
    if ($file.Extension.ToLower() -eq ".mkv") {
        & $log "Plik juz posiada format MKV: $($file.Name)" "WARN"
        return $true
    }

    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        $OutputPath = Join-Path $file.DirectoryName ("$($file.BaseName).mkv")
    }

    if (Test-Path -LiteralPath $OutputPath) {
        & $log "Plik wyjsciowy juz istnieje: $OutputPath" "WARN"
        return $false
    }

    $ffmpeg = Ensure-FFmpeg -LogCallback $LogCallback
    if (-not $ffmpeg) { return $false }

    $activeEncoder = Resolve-OptimalEncoder -RequestedEncoder $Encoder -CodecChoice $CodecChoice
    & $log "Konwertowanie: $($file.Name) do MKV (Enkoder: $activeEncoder)..." "INFO"

    # Odczyt strumieni i metadanych formatu przez ffprobe
    $json = & ffprobe -v quiet -print_format json -show_streams -show_format "$($file.FullName)" 2>$null | Out-String
    $streamData = $null
    if ($json) {
        try { $streamData = $json | ConvertFrom-Json } catch {}
    }

    $totalDurationSec = 0.0
    if ($streamData -and $streamData.format -and $streamData.format.duration) {
        [double]::TryParse($streamData.format.duration, [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$totalDurationSec) | Out-Null
    }
    if ($totalDurationSec -le 0.0 -and $streamData -and $streamData.streams) {
        foreach ($s in $streamData.streams) {
            if ($s.duration) {
                $sd = 0.0
                if ([double]::TryParse($s.duration, [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$sd) -and $sd -gt $totalDurationSec) {
                    $totalDurationSec = $sd
                }
            }
        }
    }
    if ($totalDurationSec -le 0.0) {
        $rawDur = (& ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$($file.FullName)" 2>$null)
        if ($rawDur) {
            [double]::TryParse($rawDur.ToString().Trim(), [System.Globalization.NumberStyles]::Any, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$totalDurationSec) | Out-Null
        }
    }

    $mapArgs = @()
    $hasMpeg4Video = $false
    $hasMovTextSub = $false

    if ($streamData -and $streamData.streams) {
        foreach ($s in $streamData.streams) {
            if ($s.codec_name -and $s.codec_name -ne 'none' -and $s.codec_name -ne 'unknown') {
                if ($s.codec_type -in @('video', 'audio', 'subtitle')) {
                    $mapArgs += @('-map', "0:$($s.index)")
                    if ($s.codec_type -eq 'video' -and ($s.codec_name -match 'mpeg4|xvid|msmpeg4|divx')) {
                        $hasMpeg4Video = $true
                    }
                    if ($s.codec_type -eq 'subtitle' -and $s.codec_name -eq 'mov_text') {
                        $hasMovTextSub = $true
                    }
                }
            }
        }
    }

    if ($mapArgs.Count -eq 0) {
        $mapArgs = @('-map', '0')
    }

    $qInput = "`"$($file.FullName)`""
    $qOutput = "`"$OutputPath`""
    $inputArgs = @('-fflags', '+genpts', '-avoid_negative_ts', 'make_zero', '-i', $qInput)
    $subArgs = if ($hasMovTextSub) { @('-c:s', 'srt') } else { @('-c:s', 'copy') }
    $converted = $false
    $errLogPath = Join-Path $env:TEMP "ffmpeg_mkv_$([Guid]::NewGuid().ToString('N')).log"

    $runFfmpegWithProgress = {
        param([string[]]$cmdArgs, [string]$targetErrLog)

        $quotedList = @()
        foreach ($arg in $cmdArgs) {
            $trimmed = if ($arg.StartsWith('"') -and $arg.EndsWith('"') -and $arg.Length -ge 2) {
                $arg.Substring(1, $arg.Length - 2)
            } else {
                $arg
            }
            if ($trimmed -match '[\s"&^()]') {
                $clean = $trimmed -replace '"', '\"'
                $quotedList += "`"$clean`""
            } else {
                $quotedList += $trimmed
            }
        }

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $ffmpeg
        $psi.Arguments = "-progress pipe:1 -nostats $($quotedList -join ' ')"
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
        $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        $proc = [System.Diagnostics.Process]::Start($psi)
        $errTask = $proc.StandardError.ReadToEndAsync()
        $currentFps = ""
        $currentSpeed = ""
        $lastPct = -1.0

        while (-not $proc.StandardOutput.EndOfStream) {
            $line = $proc.StandardOutput.ReadLine()
            if ($line) {
                if ($line -match '^fps=(.+)') { $currentFps = $matches[1].Trim() }
                elseif ($line -match '^speed=(.+)') { $currentSpeed = $matches[1].Trim() }
                elseif ($line -match '^out_time_us=(\d+)') {
                    $us = [int64]$matches[1]
                    $sec = $us / 1000000.0
                    $pct = if ($totalDurationSec -gt 0) {
                        [Math]::Min(100.0, [Math]::Max(0.0, [Math]::Round(($sec / $totalDurationSec) * 100.0, 1)))
                    } else { 0.0 }

                    if ($ProgressCallback -and ($pct -ne $lastPct)) {
                        $lastPct = $pct
                        $timeStr = [TimeSpan]::FromSeconds([Math]::Floor($sec)).ToString('hh\:mm\:ss')
                        $speedPart = if ($currentSpeed) { " | $currentSpeed" } else { "" }
                        $statusStr = if ($totalDurationSec -gt 0) {
                            $durStr = [TimeSpan]::FromSeconds([Math]::Floor($totalDurationSec)).ToString('hh\:mm\:ss')
                            "$pct% ($timeStr / $durStr$speedPart)"
                        } else {
                            "$pct% ($timeStr$speedPart)"
                        }
                        & $ProgressCallback $pct $statusStr
                    }
                }
                elseif ($line -match '^progress=end') {
                    if ($ProgressCallback) {
                        & $ProgressCallback 100.0 "100% (Ukonczono)"
                    }
                }
            }
        }
        $proc.WaitForExit()
        $errText = $errTask.GetAwaiter().GetResult()
        if ($errText) {
            Set-Content -Path $targetErrLog -Value $errText -Encoding UTF8 -ErrorAction SilentlyContinue
        }
        return $proc.ExitCode
    }

    # Proba 1: tryb bezstratny (copy)
    if ($CodecChoice -match "copy") {
        & $log "Tryb 1: bezstratna kopia strumieni (copy)..." "INFO"
        $bsfArgs = if ($hasMpeg4Video) { @('-bsf:v', 'mpeg4_unpack_bframes') } else { @() }
        $copyArgs = $inputArgs + $mapArgs + @('-c', 'copy') + $bsfArgs + $subArgs + @('-y', $qOutput, '-loglevel', 'error')

        $ec1 = & $runFfmpegWithProgress $copyArgs $errLogPath
        if ($ec1 -eq 0 -and (Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
            $converted = $true
        } else {
            if (Test-Path -LiteralPath $OutputPath) { Remove-Item -LiteralPath $OutputPath -Force -ErrorAction SilentlyContinue }
            & $log "Tryb 1 (kopia bezstratna) nie powiodl sie. Uruchamianie Proby 2 (wideo copy, audio -> AAC)..." "WARN"

            # Proba 2: wideo copy, audio transkodowane do AAC (dla niekompatybilnych znacznikow audio w AVI/MKV)
            $copyVideoArgs = $inputArgs + $mapArgs + @('-c:v', 'copy') + $bsfArgs + @('-c:a', 'aac', '-b:a', '256k') + $subArgs + @('-y', $qOutput, '-loglevel', 'error')
            $ec2 = & $runFfmpegWithProgress $copyVideoArgs $errLogPath
            if ($ec2 -eq 0 -and (Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
                $converted = $true
                & $log "Proba 2 powiodla sie: wideo zachowane bezstratnie (copy), audio zoptymalizowane do AAC (256 kbps)." "OK"
            } else {
                if (Test-Path -LiteralPath $OutputPath) { Remove-Item -LiteralPath $OutputPath -Force -ErrorAction SilentlyContinue }
                & $log "Tryb 2 nie powiodl sie. Uruchamianie Proby 3 (pelne transkodowanie H.264 w jakosci wizualnie bezstratnej CRF 18 + AAC)..." "WARN"

                # Proba 3: pelne transkodowanie H.264 (CRF 18 / najwyzsza jakosc) + AAC
                $transVideoEncoder = Resolve-OptimalEncoder -RequestedEncoder $Encoder -CodecChoice "H.264"
                $encVideoArgs = if ($transVideoEncoder -match "nvenc") {
                    @('-c:v', $transVideoEncoder, '-cq', '18', '-preset', 'p6', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr', '-c:a', 'aac', '-b:a', '256k')
                } elseif ($transVideoEncoder -match "qsv") {
                    @('-c:v', $transVideoEncoder, '-global_quality', '18', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr', '-c:a', 'aac', '-b:a', '256k')
                } elseif ($transVideoEncoder -match "amf") {
                    @('-c:v', $transVideoEncoder, '-quality', 'quality', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr', '-c:a', 'aac', '-b:a', '256k')
                } else {
                    @('-c:v', 'libx264', '-crf', '18', '-preset', 'fast', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr', '-c:a', 'aac', '-b:a', '256k')
                }

                $fixInputArgs = @('-fflags', '+genpts', '-avoid_negative_ts', 'make_zero', '-i', $qInput)
                $fallbackArgs = $fixInputArgs + $mapArgs + $encVideoArgs + $subArgs + @('-y', $qOutput, '-loglevel', 'error')
                $ec3 = & $runFfmpegWithProgress $fallbackArgs $errLogPath
                if ($ec3 -eq 0 -and (Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
                    $converted = $true
                    & $log "Proba 3 powiodla sie: film zostal przekonwertowany do H.264 (CRF 18 - jakosc bezstratna)." "OK"
                } else {
                    $finalErr = if (Test-Path $errLogPath) { (Get-Content $errLogPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue).Trim() } else { "" }
                    if ($finalErr) {
                        & $log "Szczegoly bledu z silnika FFmpeg: $finalErr" "ERROR"
                    }
                }
            }
        }
        if (Test-Path $errLogPath) { Remove-Item $errLogPath -Force -ErrorAction SilentlyContinue }
    } else {
        # Transkodowanie wideo (H.264 / H.265) z wymuszeniem stalego klatkazu (CFR), pelna kompatybilnoscia sprzetowa i kopia audio
        $encVideoArgs = if ($activeEncoder -match "nvenc") {
            @('-c:v', $activeEncoder, '-cq', '18', '-preset', 'p6', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
        } elseif ($activeEncoder -match "qsv") {
            @('-c:v', $activeEncoder, '-global_quality', '18', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
        } elseif ($activeEncoder -match "amf") {
            @('-c:v', $activeEncoder, '-quality', 'quality', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
        } elseif ($activeEncoder -match "libx265") {
            @('-c:v', 'libx265', '-crf', '20', '-preset', 'fast', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
        } else {
            @('-c:v', 'libx264', '-crf', '18', '-preset', 'fast', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
        }

        # Krok 1: Wideo plynne (CFR), bezstratna kopia audio (-c:a copy)
        $fullArgs = $inputArgs + $mapArgs + $encVideoArgs + @('-c:a', 'copy') + $subArgs + @('-y', $qOutput, '-loglevel', 'error')
        $ec1 = & $runFfmpegWithProgress $fullArgs $errLogPath
        if ($ec1 -eq 0 -and (Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
            $converted = $true
        } else {
            if (Test-Path -LiteralPath $OutputPath) { Remove-Item -LiteralPath $OutputPath -Force -ErrorAction SilentlyContinue }
            $cpuCodec = if ($CodecChoice -match "H.265|HEVC") { "libx265" } else { "libx264" }
            $cpuCrf = if ($cpuCodec -eq "libx265") { "20" } else { "18" }
            & $log "Tryb z kopia audio lub enkoder $activeEncoder zwrocil blad. Uruchamianie uniwersalnego fallbacku CPU ($cpuCodec CFR + AAC)..." "WARN"

            # Krok 2: Fallback CPU z uniwersalnym audio AAC (256 kbps)
            $cpuVideoArgs = @('-c:v', $cpuCodec, '-crf', $cpuCrf, '-preset', 'fast', '-pix_fmt', 'yuv420p', '-fps_mode', 'cfr')
            $fallbackArgs = $inputArgs + $mapArgs + $cpuVideoArgs + @('-c:a', 'aac', '-b:a', '256k') + $subArgs + @('-y', $qOutput, '-loglevel', 'error')
            $ec2 = & $runFfmpegWithProgress $fallbackArgs $errLogPath
            if ($ec2 -eq 0 -and (Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
                $converted = $true
            } else {
                $finalErr = if (Test-Path $errLogPath) { (Get-Content $errLogPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue).Trim() } else { "" }
                if ($finalErr) {
                    & $log "Szczegoly bledu z silnika FFmpeg: $finalErr" "ERROR"
                }
            }
        }
        if (Test-Path $errLogPath) { Remove-Item $errLogPath -Force -ErrorAction SilentlyContinue }
    }

    # Weryfikacja bezpieczenstwa przed usunieciem pliku zrodlowego
    if ($converted) {
        if ((Test-Path -LiteralPath $OutputPath) -and (Get-Item -LiteralPath $OutputPath).Length -gt 0) {
            if ($ProgressCallback) {
                & $ProgressCallback 100.0 "100% (Ukonczono pomyslnie)"
            }
            & $log "Sukces: Utworzono poprawny plik MKV: $OutputPath" "OK"
            if ($DeleteOriginal) {
                Remove-Item -LiteralPath $file.FullName -Force
                & $log "Usunieto oryginalny plik: $($file.Name)" "INFO"
            }
            return $true
        } else {
            if ($ProgressCallback) {
                & $ProgressCallback 0.0 "Blad: Plik wyjsciowy jest pusty"
            }
            & $log "Plik wyjsciowy nie zostal utworzony lub jest pusty." "ERROR"
            return $false
        }
    } else {
        if (Test-Path -LiteralPath $OutputPath) { Remove-Item -LiteralPath $OutputPath -Force }
        if ($ProgressCallback) {
            & $ProgressCallback 0.0 "Blad: Konwersja nie powiodla sie"
        }
        & $log "Konwersja nie powiodla sie: $($file.Name)" "ERROR"
        return $false
    }
}

function Convert-MediaToGif {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$InputPath,

        [Parameter(Mandatory = $true)]
        [string]$OutputPath,

        [string]$StartTime = "00:00:00",
        [string]$Duration = "5",
        [int]$Fps = 15,
        [int]$Width = 640,
        [bool]$UsePalette = $true,
        [string]$LoopVal = "0",
        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    $ffmpeg = Ensure-FFmpeg -LogCallback $LogCallback
    if (-not $ffmpeg) { return $false }

    $baseFilter = "fps=$Fps"
    if ($Width -gt 0) {
        $baseFilter += ",scale=${Width}:-1:flags=lanczos"
    }

    if ($UsePalette) {
        $filterComplex = "[0:v] $baseFilter,split [a][b];[a] palettegen=stats_mode=diff [p];[b][p] paletteuse=dither=bayer:bayer_scale=5"
    } else {
        $filterComplex = "[0:v] $baseFilter"
    }

    $argsList = [System.Collections.ArrayList]::new()
    if (-not [string]::IsNullOrWhiteSpace($StartTime) -and $StartTime -ne "00:00:00") {
        [void]$argsList.Add("-ss")
        [void]$argsList.Add($StartTime)
    }
    if (-not [string]::IsNullOrWhiteSpace($Duration) -and $Duration -ne "0") {
        [void]$argsList.Add("-t")
        [void]$argsList.Add($Duration)
    }

    foreach ($item in @("-i", $InputPath, "-filter_complex", "`"$filterComplex`"", "-loop", $LoopVal, "-y", $OutputPath, "-loglevel", "warning")) {
        [void]$argsList.Add($item)
    }

    $p = Start-Process -FilePath $ffmpeg -ArgumentList ($argsList.ToArray()) -NoNewWindow -Wait -PassThru
    if ($p.ExitCode -eq 0 -and (Test-Path $OutputPath) -and (Get-Item $OutputPath).Length -gt 0) {
        $len = (Get-Item $OutputPath).Length
        $lenStr = if ($len -gt 1MB) { "$([math]::Round($len / 1MB, 2)) MB" } else { "$([math]::Round($len / 1KB, 1)) KB" }
        & $log "GIF utworzony pomyslnie: $OutputPath ($lenStr)" "OK"
        return $true
    } else {
        & $log "Blad podczas generowania pliku GIF (Kod FFmpeg: $($p.ExitCode))." "ERROR"
        return $false
    }
}

function Start-DesktopScreenRecording {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$OutputPath,

        [int]$X = 0,
        [int]$Y = 0,
        [int]$Width = 0,
        [int]$Height = 0,
        [int]$Fps = 15,
        [bool]$DrawMouse = $true,
        [int]$DurationSeconds = 0,
        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    $ffmpeg = Ensure-FFmpeg -LogCallback $LogCallback
    if (-not $ffmpeg) { return $false }

    if ($Width -le 0 -or $Height -le 0) {
        $screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        $Width = $screen.Width
        $Height = $screen.Height
        $X = 0
        $Y = 0
    }

    & $log "Rozpoczynanie rejestracji obszaru (${Width}x${Height} od [$X, $Y], $Fps FPS, Kursor: $DrawMouse)..." "INFO"
    $ok = [ToolboxEngine.ScreenRecorder]::StartRecording($ffmpeg, $OutputPath, $X, $Y, $Width, $Height, $Fps, $DrawMouse, $DurationSeconds)

    if (-not $ok) {
        $err = [ToolboxEngine.ScreenRecorder]::GetLastError()
        & $log "Blad uruchamiania rejestratora ekranu: $err" "ERROR"
        return $false
    }

    return $true
}

function Stop-DesktopScreenRecording {
    [CmdletBinding()]
    param([scriptblock]$LogCallback = $null)

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    & $log "Zatrzymywanie rejestracji pulpitu i finalizowanie strumienia..." "INFO"
    $ok = [ToolboxEngine.ScreenRecorder]::StopRecording()
    return $ok
}

function Install-WinGetApps {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$AppIDs,

        [Parameter(Mandatory = $false)]
        [string]$SteamInstallPath = $null,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-IsAdmin)) {
        & $log "UWAGA: Konsola nie dziala w trybie administratora. Czesc instalatorow maszynowych moze wymagac podniesienia uprawnien." "WARN"
    }

    & $log "Aktualizacja repozytorium WinGet..." "INFO"
    winget source update | Out-Null

    $successCount = 0
    foreach ($id in $AppIDs) {
        & $log "Instalowanie/Aktualizowanie pakietu: $id w trybie cichym..." "INFO"
        $args = @("install", "--id", $id, "--exact", "--silent", "--accept-package-agreements", "--accept-source-agreements", "--disable-interactivity")
        
        if ($id -eq "Valve.Steam" -and -not [string]::IsNullOrWhiteSpace($SteamInstallPath)) {
            $normPath = $SteamInstallPath.Trim()
            if ($normPath -match '^[A-Za-z]:\\?$') {
                $normPath = Join-Path ($normPath.TrimEnd('\') + '\') "Steam"
            }
            if (-not (Test-Path $normPath)) {
                New-Item -ItemType Directory -Path $normPath -Force -ErrorAction SilentlyContinue | Out-Null
            }
            & $log "Lokalizacja docelowa Steam: $normPath (tryb cichy)" "INFO"
            $args += @("--location", "`"$normPath`"")
        }

        $p = Start-Process -FilePath "winget.exe" -ArgumentList $args -Wait -NoNewWindow -PassThru

        if ($p.ExitCode -eq 0 -or $p.ExitCode -eq -2131411130) {
            & $log "Sukces: $id zostal pomyslnie zainstalowany / zaktualizowany." "OK"
            $successCount++
        } else {
            & $log "Blad: Instalacja $id zakonczona kodem wyjscia $($p.ExitCode)." "ERROR"
        }
    }

    & $log "Zakonczono przetwarzanie pakietow ($successCount z $($AppIDs.Count) zainstalowanych)." "INFO"
}

function Update-WinGetApps {
    [CmdletBinding()]
    param(
        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-IsAdmin)) {
        & $log "UWAGA: Brak uprawnien administratora. Czesc aktualizacji maszynowych moze wymagac podniesienia uprawnien." "WARN"
    }

    & $log "Rozpoczynam masowa aktualizacje wszystkich programow w pelnym trybie cichym (winget upgrade --all --silent)..." "INFO"
    
    $args = @(
        "upgrade",
        "--all",
        "--silent",
        "--accept-package-agreements",
        "--accept-source-agreements",
        "--disable-interactivity",
        "--include-unknown"
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "cmd.exe"
    $psi.Arguments = "/c ""`"winget.exe`" $($args -join ' ') 2>&1`""
    $psi.RedirectStandardOutput = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $p = [System.Diagnostics.Process]::Start($psi)
    while (-not $p.StandardOutput.EndOfStream) {
        $line = $p.StandardOutput.ReadLine()
        if ($line -and -not [string]::IsNullOrWhiteSpace($line)) {
            $cleanLine = $line.Trim()
            if ($cleanLine -match 'Pomyślnie zaktualizowano|Successfully installed|Successfully updated|zaktualizowany') {
                & $log $cleanLine "OK"
            } elseif ($cleanLine -match 'Błąd|Error|failed|Failed|Niepowodzenie') {
                & $log $cleanLine "WARN"
            } elseif ($cleanLine -match 'Pobieranie|Downloading|Instalowanie|Installing|Weryfikowanie|Found|Znaleziono') {
                & $log $cleanLine "INFO"
            }
        }
    }
    $p.WaitForExit()

    if ($p.ExitCode -eq 0 -or $p.ExitCode -eq -2131411130) {
        & $log "Wszystkie dostepne pakiety oprogramowania zostaly pomyslnie zaktualizowane w trybie cichym." "OK"
        return $true
    } else {
        & $log "Aktualizacja zakonczona z kodem wyjscia $($p.ExitCode)." "WARN"
        return $false
    }
}

function Get-StorageDriveInventory {
    [CmdletBinding()]
    param()

    try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()

    # Krok 1: Identyfikacja dysku fizycznego systemu operacyjnego
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}

    try {
        $cPart = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$sysDrive`:'" -ErrorAction SilentlyContinue
        if ($cPart) {
            $parts = Get-CimAssociatedInstance -InputObject $cPart -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
            foreach ($p in $parts) {
                $drives = Get-CimAssociatedInstance -InputObject $p -ResultClassName Win32_DiskDrive -ErrorAction SilentlyContinue
                foreach ($d in $drives) { [void]$sysDiskIndices.Add([int]$d.Index) }
            }
        }
    } catch {}

    $result = [System.Collections.ArrayList]::new()
    $processedLetters = [System.Collections.Generic.HashSet[string]]::new()
    $processedDisks = [System.Collections.Generic.HashSet[int]]::new()

    # Krok 2: Skanowanie dyskow fizycznych przez WMI / CIM (niezalezne od uprawnien i buforowania)
    try {
        $allWmiDisks = Get-CimInstance Win32_DiskDrive -ErrorAction SilentlyContinue
        foreach ($dd in $allWmiDisks) {
            $diskIndex = [int]$dd.Index
            if ($sysDiskIndices.Contains($diskIndex)) { continue }
            [void]$processedDisks.Add($diskIndex)

            $partitions = Get-CimAssociatedInstance -InputObject $dd -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
            if (-not $partitions -or $partitions.Count -eq 0) {
                $rawSize = if ($dd.Size -gt 0) { [Math]::Round($dd.Size / 1GB, 2) } else { 0 }
                $rawStatus = if ($rawSize -eq 0) { "Brak nosnika (0 GB)" } else { "Wymaga partycjonowania" }
                $rawLabel = if ($rawSize -eq 0) { "(Czytnik pusty)" } else { "(Niezainicjalizowany)" }
                [void]$result.Add([PSCustomObject]@{
                    DriveLetter      = "(Dysk $diskIndex - RAW)"
                    Label            = $rawLabel
                    FileSystem       = "RAW"
                    SizeGB           = $rawSize
                    FreeGB           = 0
                    DiskNumber       = $diskIndex
                    PartitionNumber  = $null
                    Model            = $dd.Model
                    BusType          = $dd.InterfaceType
                    MediaType        = "Dysk fizyczny"
                    HealthStatus     = $rawStatus
                    BitLockerStatus  = "Niedostepny"
                    BitLockerPercent = 0
                    NeedsSetup       = $true
                })
            } else {
                foreach ($p in $partitions) {
                    $logicals = Get-CimAssociatedInstance -InputObject $p -ResultClassName Win32_LogicalDisk -ErrorAction SilentlyContinue
                    if ($logicals -and $logicals.Count -gt 0) {
                        foreach ($ld in $logicals) {
                            $dl = $ld.DeviceID.ToUpper()
                            [void]$processedLetters.Add($dl)

                            $blStatus = "Niezbadany"
                            $blPercent = 0
                            if (Test-IsAdmin) {
                                try {
                                    $bl = Get-BitLockerVolume -MountPoint $dl -ErrorAction SilentlyContinue
                                    if ($bl) {
                                        $blStatus = $bl.VolumeStatus.ToString()
                                        $blPercent = [int][Math]::Floor($bl.EncryptionPercentage)
                                    }
                                } catch {}
                            } else {
                                $blStatus = "Wymaga Administratora"
                            }

                            [void]$result.Add([PSCustomObject]@{
                                DriveLetter      = $dl
                                Label            = if ($ld.VolumeName) { $ld.VolumeName } else { "(Brak etykiety)" }
                                FileSystem       = if ($ld.FileSystem) { $ld.FileSystem } else { "Nieznany" }
                                SizeGB           = [Math]::Round($ld.Size / 1GB, 2)
                                FreeGB           = [Math]::Round($ld.FreeSpace / 1GB, 2)
                                DiskNumber       = $diskIndex
                                PartitionNumber  = $p.Index
                                Model            = $dd.Model
                                BusType          = $dd.InterfaceType
                                MediaType        = "Wolumin"
                                HealthStatus     = "Dostepny"
                                BitLockerStatus  = $blStatus
                                BitLockerPercent = $blPercent
                                NeedsSetup       = $false
                            })
                        }
                    } else {
                        [void]$result.Add([PSCustomObject]@{
                            DriveLetter      = "(Dysk $diskIndex Part $($p.Index) - Brak litery)"
                            Label            = "(Brak litery)"
                            FileSystem       = "Nieznany"
                            SizeGB           = [Math]::Round($p.Size / 1GB, 2)
                            FreeGB           = 0
                            DiskNumber       = $diskIndex
                            PartitionNumber  = $p.Index
                            Model            = $dd.Model
                            BusType          = $dd.InterfaceType
                            MediaType        = "Partycja"
                            HealthStatus     = "Wymaga litery"
                            BitLockerStatus  = "Niedostepny"
                            BitLockerPercent = 0
                            NeedsSetup       = $true
                        })
                    }
                }
            }
        }
    } catch {}

    # Krok 3: Skanowanie dyskow przez modul Storage (Get-Disk)
    try {
        $storageDisks = Get-Disk -ErrorAction SilentlyContinue
        foreach ($sd in $storageDisks) {
            $sdNum = [int]$sd.Number
            if ($sysDiskIndices.Contains($sdNum) -or $processedDisks.Contains($sdNum)) { continue }
            [void]$processedDisks.Add($sdNum)

            $sdParts = Get-Partition -DiskNumber $sdNum -ErrorAction SilentlyContinue
            if (-not $sdParts -or $sdParts.Count -eq 0 -or $sd.PartitionStyle -eq 'RAW') {
                $sdRawSize = if ($sd.Size -gt 0) { [Math]::Round($sd.Size / 1GB, 2) } else { 0 }
                $sdRawStatus = if ($sdRawSize -eq 0 -or $sd.OperationalStatus -eq 'No Media') { "Brak nosnika (0 GB)" } else { $sd.HealthStatus.ToString() }
                $sdRawLabel = if ($sdRawSize -eq 0) { "(Czytnik pusty)" } else { "(Niezainicjalizowany)" }
                [void]$result.Add([PSCustomObject]@{
                    DriveLetter      = "(Dysk $sdNum - RAW)"
                    Label            = $sdRawLabel
                    FileSystem       = "RAW"
                    SizeGB           = $sdRawSize
                    FreeGB           = 0
                    DiskNumber       = $sdNum
                    PartitionNumber  = $null
                    Model            = $sd.FriendlyName
                    BusType          = $sd.BusType.ToString()
                    MediaType        = $sd.MediaType.ToString()
                    HealthStatus     = $sdRawStatus
                    BitLockerStatus  = "Niedostepny"
                    BitLockerPercent = 0
                    NeedsSetup       = $true
                })
            } else {
                foreach ($sp in $sdParts) {
                    if ($sp.DriveLetter) {
                        $dl = "$($sp.DriveLetter):".ToUpper()
                        if ($processedLetters.Contains($dl)) { continue }
                        [void]$processedLetters.Add($dl)

                        [void]$result.Add([PSCustomObject]@{
                            DriveLetter      = $dl
                            Label            = "(Wolumin)"
                            FileSystem       = "Nieznany"
                            SizeGB           = [Math]::Round($sp.Size / 1GB, 2)
                            FreeGB           = 0
                            DiskNumber       = $sdNum
                            PartitionNumber  = $sp.PartitionNumber
                            Model            = $sd.FriendlyName
                            BusType          = $sd.BusType.ToString()
                            MediaType        = $sd.MediaType.ToString()
                            HealthStatus     = $sd.HealthStatus.ToString()
                            BitLockerStatus  = "Niezbadany"
                            BitLockerPercent = 0
                            NeedsSetup       = $false
                        })
                    }
                }
            }
        }
    } catch {}

    # Krok 4: Bezposrednie odpytanie API DriveInfo (natychmiastowe wykrycie pendrive / dyskow USB)
    try {
        $nativeDrives = [System.IO.DriveInfo]::GetDrives()
        foreach ($nd in $nativeDrives) {
            $letter = $nd.Name.Substring(0, 2).ToUpper()
            if ($letter -eq "$sysDrive`:" -or $nd.DriveType -eq "CDRom" -or $nd.DriveType -eq "Network") { continue }
            if ($processedLetters.Contains($letter)) { continue }
            [void]$processedLetters.Add($letter)

            $lbl = if ($nd.IsReady) { $nd.VolumeLabel } else { "(Nosnik niegotowy)" }
            $fs = if ($nd.IsReady) { $nd.DriveFormat } else { "Nieznany" }
            $sz = if ($nd.IsReady) { [Math]::Round($nd.TotalSize / 1GB, 2) } else { 0 }
            $fr = if ($nd.IsReady) { [Math]::Round($nd.TotalFreeSpace / 1GB, 2) } else { 0 }

            $resolvedDiskNum = $null
            try {
                $part = Get-Partition -DriveLetter $letter.Substring(0, 1) -ErrorAction SilentlyContinue
                if ($part) { $resolvedDiskNum = [int]$part.DiskNumber }
            } catch {}

            $blStatus = "Niezbadany"
            $blPercent = 0
            if (Test-IsAdmin) {
                try {
                    $bl = Get-BitLockerVolume -MountPoint $letter -ErrorAction SilentlyContinue
                    if ($bl) {
                        $blStatus = $bl.VolumeStatus.ToString()
                        $blPercent = [int][Math]::Floor($bl.EncryptionPercentage)
                    }
                } catch {}
            }

            [void]$result.Add([PSCustomObject]@{
                DriveLetter      = $letter
                Label            = $lbl
                FileSystem       = $fs
                SizeGB           = $sz
                FreeGB           = $fr
                DiskNumber       = $resolvedDiskNum
                PartitionNumber  = $null
                Model            = "Nosnik wymienny ($($nd.DriveType))"
                BusType          = "USB/Wymienny"
                MediaType        = $nd.DriveType.ToString()
                HealthStatus     = if ($nd.IsReady) { "Gotowy" } else { "Wymaga montowania" }
                BitLockerStatus  = $blStatus
                BitLockerPercent = $blPercent
                NeedsSetup       = (-not $nd.IsReady)
            })
        }
    } catch {}

    return ,$result
}

function Get-StorageDriveHierarchy {
    [CmdletBinding()]
    param()

    try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()

    # Krok 1: Identyfikacja dysku fizycznego systemu operacyjnego Windows (SecOps)
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}

    try {
        $cPart = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$sysDrive`:'" -ErrorAction SilentlyContinue
        if ($cPart) {
            $parts = Get-CimAssociatedInstance -InputObject $cPart -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
            foreach ($p in $parts) {
                $drives = Get-CimAssociatedInstance -InputObject $p -ResultClassName Win32_DiskDrive -ErrorAction SilentlyContinue
                foreach ($d in $drives) { [void]$sysDiskIndices.Add([int]$d.Index) }
            }
        }
    } catch {}

    $diskDict = [System.Collections.Generic.Dictionary[int, object]]::new()
    $processedLetters = [System.Collections.Generic.HashSet[string]]::new()

    # Krok 2: Pobranie dyskow fizycznych przez modul Storage (Get-Disk)
    try {
        $storageDisks = Get-Disk -ErrorAction SilentlyContinue
        foreach ($sd in $storageDisks) {
            $sdNum = [int]$sd.Number
            if ($sysDiskIndices.Contains($sdNum)) { continue }

            $sizeGB = if ($sd.Size -gt 0) { [Math]::Round($sd.Size / 1GB, 2) } else { 0 }
            $isZero = ($sizeGB -le 0 -or $sd.OperationalStatus -eq 'No Media')
            $styleStr = if ($sd.PartitionStyle) { $sd.PartitionStyle.ToString() } else { "RAW" }

            $diskObj = [PSCustomObject]@{
                DiskNumber        = $sdNum
                Model             = $sd.FriendlyName
                BusType           = $sd.BusType.ToString()
                PartitionStyle    = $styleStr
                SizeGB            = $sizeGB
                HealthStatus      = if ($isZero) { "Brak nosnika (0 GB)" } else { $sd.HealthStatus.ToString() }
                OperationalStatus = $sd.OperationalStatus.ToString()
                IsZeroSize        = $isZero
                Partitions        = [System.Collections.ArrayList]::new()
            }
            $diskDict[$sdNum] = $diskObj
        }
    } catch {}

    # Krok 3: Uzupelnienie dyskow fizycznych z Win32_DiskDrive (jesli Get-Disk pominelo specyficzny kontroler USB)
    try {
        $wmiDisks = Get-CimInstance Win32_DiskDrive -ErrorAction SilentlyContinue
        foreach ($wd in $wmiDisks) {
            $wdNum = [int]$wd.Index
            if ($sysDiskIndices.Contains($wdNum)) { continue }

            if (-not $diskDict.ContainsKey($wdNum)) {
                $rawSize = if ($wd.Size -gt 0) { [Math]::Round($wd.Size / 1GB, 2) } else { 0 }
                $isZero = ($rawSize -le 0)
                $diskObj = [PSCustomObject]@{
                    DiskNumber        = $wdNum
                    Model             = $wd.Model
                    BusType           = if ($wd.InterfaceType) { $wd.InterfaceType } else { "USB" }
                    PartitionStyle    = "RAW"
                    SizeGB            = $rawSize
                    HealthStatus      = if ($isZero) { "Brak nosnika (0 GB)" } else { "Wymaga partycjonowania" }
                    OperationalStatus = if ($isZero) { "No Media" } else { "Online" }
                    IsZeroSize        = $isZero
                    Partitions        = [System.Collections.ArrayList]::new()
                }
                $diskDict[$wdNum] = $diskObj
            }
        }
    } catch {}

    # Krok 4: Pobranie partycji i woluminow dla kazdego wykrytego dysku fizycznego
    foreach ($dNum in $diskDict.Keys) {
        $diskEntry = $diskDict[$dNum]
        if ($diskEntry.IsZeroSize) { continue }

        # Skanowanie partycji przez Get-Partition
        try {
            $parts = Get-Partition -DiskNumber $dNum -ErrorAction SilentlyContinue | Where-Object { $_.Type -ne 'Reserved' }
            foreach ($p in $parts) {
                $pNum = [int]$p.PartitionNumber
                $pSize = [Math]::Round($p.Size / 1GB, 2)
                $dl = if ($p.DriveLetter) { "$($p.DriveLetter):".ToUpper() } else { $null }

                $lbl = "(Brak etykiety)"
                $fs = "Nieznany"
                $fr = 0
                $blStatus = "Niezbadany"
                $blPercent = 0

                if ($dl) {
                    [void]$processedLetters.Add($dl)
                    try {
                        $di = [System.IO.DriveInfo]::new($dl.Substring(0, 1))
                        if ($di.IsReady) {
                            if ($di.VolumeLabel) { $lbl = $di.VolumeLabel }
                            if ($di.DriveFormat) { $fs = $di.DriveFormat }
                            $fr = [Math]::Round($di.TotalFreeSpace / 1GB, 2)
                        }
                    } catch {}

                    if (Test-IsAdmin) {
                        try {
                            $bl = Get-BitLockerVolume -MountPoint $dl -ErrorAction SilentlyContinue
                            if ($bl) {
                                $blStatus = $bl.VolumeStatus.ToString()
                                $blPercent = [int][Math]::Floor($bl.EncryptionPercentage)
                            }
                        } catch {}
                    } else {
                        $blStatus = "Wymaga Administratora"
                    }
                }

                $partObj = [PSCustomObject]@{
                    PartitionNumber  = $pNum
                    DriveLetter      = $dl
                    Label            = $lbl
                    FileSystem       = $fs
                    SizeGB           = $pSize
                    FreeGB           = $fr
                    BitLockerStatus  = $blStatus
                    BitLockerPercent = $blPercent
                    DiskNumber       = $dNum
                    Model            = $diskEntry.Model
                    BusType          = $diskEntry.BusType
                    NeedsSetup       = (-not $dl)
                }
                [void]$diskEntry.Partitions.Add($partObj)
            }
        } catch {}

        # Jesli Get-Partition nie zwrocilo partycji (np. specyficzny kontroler USB), sprawdz relacje CIM
        if ($diskEntry.Partitions.Count -eq 0) {
            try {
                $wmiDisk = Get-CimInstance Win32_DiskDrive -Filter "Index=$dNum" -ErrorAction SilentlyContinue
                if ($wmiDisk) {
                    $wmiParts = Get-CimAssociatedInstance -InputObject $wmiDisk -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
                    foreach ($wp in $wmiParts) {
                        $wpSize = [Math]::Round($wp.Size / 1GB, 2)
                        $logicals = Get-CimAssociatedInstance -InputObject $wp -ResultClassName Win32_LogicalDisk -ErrorAction SilentlyContinue
                        if ($logicals -and $logicals.Count -gt 0) {
                            foreach ($ld in $logicals) {
                                $dl = $ld.DeviceID.ToUpper()
                                [void]$processedLetters.Add($dl)
                                $partObj = [PSCustomObject]@{
                                    PartitionNumber  = [int]$wp.Index
                                    DriveLetter      = $dl
                                    Label            = if ($ld.VolumeName) { $ld.VolumeName } else { "(Brak etykiety)" }
                                    FileSystem       = if ($ld.FileSystem) { $ld.FileSystem } else { "Nieznany" }
                                    SizeGB           = [Math]::Round($ld.Size / 1GB, 2)
                                    FreeGB           = [Math]::Round($ld.FreeSpace / 1GB, 2)
                                    BitLockerStatus  = "Niezbadany"
                                    BitLockerPercent = 0
                                    DiskNumber       = $dNum
                                    Model            = $diskEntry.Model
                                    BusType          = $diskEntry.BusType
                                    NeedsSetup       = $false
                                }
                                [void]$diskEntry.Partitions.Add($partObj)
                            }
                        } else {
                            $partObj = [PSCustomObject]@{
                                PartitionNumber  = [int]$wp.Index
                                DriveLetter      = $null
                                Label            = "(Brak litery)"
                                FileSystem       = "RAW"
                                SizeGB           = $wpSize
                                FreeGB           = 0
                                BitLockerStatus  = "Niedostepny"
                                BitLockerPercent = 0
                                DiskNumber       = $dNum
                                Model            = $diskEntry.Model
                                BusType          = $diskEntry.BusType
                                NeedsSetup       = $true
                            }
                            [void]$diskEntry.Partitions.Add($partObj)
                        }
                    }
                }
            } catch {}
        }
    }

    # Krok 5: Bezposrednie wykrywanie nosnikow DriveInfo (np. pendrive USB)
    try {
        $nativeDrives = [System.IO.DriveInfo]::GetDrives()
        foreach ($nd in $nativeDrives) {
            $letter = $nd.Name.Substring(0, 2).ToUpper()
            if ($letter -eq "$sysDrive`:" -or $nd.DriveType -eq "CDRom" -or $nd.DriveType -eq "Network") { continue }
            if ($processedLetters.Contains($letter)) { continue }

            $resolvedDiskNum = $null
            try {
                $part = Get-Partition -DriveLetter $letter.Substring(0, 1) -ErrorAction SilentlyContinue
                if ($part) { $resolvedDiskNum = [int]$part.DiskNumber }
            } catch {}

            if ($resolvedDiskNum -ne $null -and $diskDict.ContainsKey($resolvedDiskNum)) {
                $dEntry = $diskDict[$resolvedDiskNum]
                $lbl = if ($nd.IsReady -and $nd.VolumeLabel) { $nd.VolumeLabel } else { "(Wolumin)" }
                $fs = if ($nd.IsReady) { $nd.DriveFormat } else { "Nieznany" }
                $sz = if ($nd.IsReady) { [Math]::Round($nd.TotalSize / 1GB, 2) } else { 0 }
                $fr = if ($nd.IsReady) { [Math]::Round($nd.TotalFreeSpace / 1GB, 2) } else { 0 }

                [void]$dEntry.Partitions.Add([PSCustomObject]@{
                    PartitionNumber  = 1
                    DriveLetter      = $letter
                    Label            = $lbl
                    FileSystem       = $fs
                    SizeGB           = $sz
                    FreeGB           = $fr
                    BitLockerStatus  = "Niezbadany"
                    BitLockerPercent = 0
                    DiskNumber       = $resolvedDiskNum
                    Model            = $dEntry.Model
                    BusType          = $dEntry.BusType
                    NeedsSetup       = $false
                })
                [void]$processedLetters.Add($letter)
            }
        }
    } catch {}

    $hierarchyList = [System.Collections.ArrayList]::new()
    foreach ($k in ($diskDict.Keys | Sort-Object)) {
        [void]$hierarchyList.Add($diskDict[$k])
    }
    return ,$hierarchyList
}

function Get-DiskHealthReport {
    [CmdletBinding()]
    param(
        [string]$DriveLetter = "",
        [int]$DiskNumber = -1
    )

    $diskNum = $null
    $dl = ""

    if ($DiskNumber -ge 0) {
        $diskNum = $DiskNumber
    } elseif ($DriveLetter) {
        if ($DriveLetter -match 'Dysk\s+(\d+)') {
            $diskNum = [int]$matches[1]
        } else {
            $dl = $DriveLetter.TrimEnd(':').ToUpper()
        }
    }

    $model = "Nieznany model"
    $busType = "USB/Wymienny"
    $mediaType = "Nieznany"
    $sizeGB = 0
    $healthStatus = "Dostepny"
    $operationalStatus = "OK"
    $temp = "Niedostepne"
    $wear = "Niedostepne"
    $readErr = "Niedostepne"
    $writeErr = "Niedostepne"
    $powerHours = "Niedostepne"

    # Jesli nie mamy diskNum, sprawdz przez litere partycji
    if ($diskNum -eq $null -and $dl) {
        try {
            $part = Get-Partition -DriveLetter $dl -ErrorAction Stop
            $diskNum = [int]$part.DiskNumber
        } catch {
            try {
                $ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$dl`:'" -ErrorAction SilentlyContinue
                if ($ld) {
                    $parts = Get-CimAssociatedInstance -InputObject $ld -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
                    if ($parts) {
                        $drives = Get-CimAssociatedInstance -InputObject $parts[0] -ResultClassName Win32_DiskDrive -ErrorAction SilentlyContinue
                        if ($drives) { $diskNum = [int]$drives[0].Index }
                    }
                }
            } catch {}
        }
    }

    # Proba odpytania modulu Storage (Get-PhysicalDisk, Get-Disk)
    if ($diskNum -ne $null) {
        try {
            $pDisk = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq $diskNum.ToString() } -ErrorAction SilentlyContinue
            if ($pDisk) {
                $model = $pDisk.FriendlyName
                $busType = $pDisk.BusType
                $mediaType = $pDisk.MediaType
                $sizeGB = [Math]::Round($pDisk.Size / 1GB, 2)
                $healthStatus = $pDisk.HealthStatus
                $operationalStatus = ($pDisk.OperationalStatus -join ', ')
            }
            $counters = Get-StorageReliabilityCounter -Disk (Get-Disk -Number $diskNum) -ErrorAction SilentlyContinue
            if ($counters) {
                if ($counters.Temperature -ne $null) { $temp = "$($counters.Temperature) °C" }
                if ($counters.Wear -ne $null) { $wear = "$($counters.Wear) %" }
                if ($counters.ReadErrorsTotal -ne $null) { $readErr = $counters.ReadErrorsTotal.ToString() }
                if ($counters.WriteErrorsTotal -ne $null) { $writeErr = $counters.WriteErrorsTotal.ToString() }
                if ($counters.PowerOnHours -ne $null) { $powerHours = "$($counters.PowerOnHours) h" }
            }
        } catch {}

        # Fallback WMI jesli model nadal nieznany
        if ($model -eq "Nieznany model") {
            try {
                $wmiDisk = Get-CimInstance Win32_DiskDrive -Filter "Index=$diskNum" -ErrorAction SilentlyContinue
                if ($wmiDisk) {
                    $model = $wmiDisk.Model
                    $busType = $wmiDisk.InterfaceType
                    $sizeGB = [Math]::Round($wmiDisk.Size / 1GB, 2)
                    $healthStatus = $wmiDisk.Status
                }
            } catch {}
        }
    } elseif ($dl) {
        try {
            $ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$dl`:'" -ErrorAction SilentlyContinue
            if ($ld) {
                $sizeGB = [Math]::Round($ld.Size / 1GB, 2)
            }
        } catch {}
    }

    $dispLetter = if ($dl) { "$dl`:" } elseif ($diskNum -ne $null) { "Dysk $diskNum" } else { "-" }

    return [PSCustomObject]@{
        DriveLetter       = $dispLetter
        DiskNumber        = $diskNum
        Model             = $model
        MediaType         = $mediaType
        BusType           = $busType
        SizeGB            = $sizeGB
        HealthStatus      = $healthStatus
        OperationalStatus = $operationalStatus
        Temperature       = $temp
        WearLevel         = $wear
        ReadErrors        = $readErr
        WriteErrors       = $writeErr
        PowerOnHours      = $powerHours
    }
}

function Mount-OrInitializeDisk {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$DiskNumber,

        [int]$PartitionNumber = 0,

        [string]$FileSystem = "NTFS",

        [string]$Label = "Tested",

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad uprawnien: Wymagane sa uprawnienia administratora do montowania/inicjalizacji dysku." "ERROR"
        return $null
    }

    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}

    if ($sysDiskIndices.Contains($DiskNumber)) {
        & $log "KRYTYCZNA BLOKADA SECOPS: Dysk $DiskNumber jest dyskiem systemowym Windows! Operacja przerwana." "ERROR"
        return $null
    }

    try {
        # Weryfikacja stanu nosnika przed inicjalizacja
        $targetDisk = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
        if (-not $targetDisk) {
            try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
            $targetDisk = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
        }
        if (-not $targetDisk) {
            & $log "Dysk fizyczny $DiskNumber nie figuruje w MSFT_Disk. Uruchamianie procedury inicjalizacji przez silnik diskpart (VDS)..." "INFO"
            $usedLetters = [System.IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name.Substring(0, 1).ToUpper() }
            $freeLetter = (69..90 | ForEach-Object { [string][char]$_ } | Where-Object { $_ -notin $usedLetters }) | Select-Object -First 1
            if (-not $freeLetter) {
                & $log "Brak dostepnych wolnych liter dysku w systemie." "ERROR"
                return $null
            }

            $dpScript = "select disk $DiskNumber`r`nclean`r`nconvert gpt`r`ncreate partition primary`r`nformat fs=$FileSystem quick label=`"$Label`"`r`nassign letter=$freeLetter`r`nrescan"
            $dpOut = $dpScript | diskpart.exe
            Start-Sleep -Milliseconds 1500
            try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

            if (Test-Path "$freeLetter`:\") {
                & $log "Dysk $DiskNumber zostal pomyslnie przygotowany przez diskpart z litera $freeLetter`:." "OK"
                return [string]"$freeLetter`:"
            } else {
                & $log "DiskPart nie udalo sie zamontowac partycji. Szczegoly: $($dpOut -join ' ')" "ERROR"
                return $null
            }
        }

        if ($targetDisk.Size -le 0 -or $targetDisk.OperationalStatus -eq 'No Media') {
            & $log "Blad nosnika: Dysk $DiskNumber zglasza rozmiar 0 bajtow (brak nosnika w czytniku lub brak karty pamieci)." "ERROR"
            return $null
        }
        # Przywrocenie stanu online i zapisu (oddzielne wywolania Set-Disk ze wzgledu na wzajemnie wykluczajace sie zestawy parametrow w PowerShell)
        if ($targetDisk.IsOffline) {
            Set-Disk -Number $DiskNumber -IsOffline $false -ErrorAction SilentlyContinue
        }
        if ($targetDisk.IsReadOnly) {
            Set-Disk -Number $DiskNumber -IsReadOnly $false -ErrorAction SilentlyContinue
        }

        $usedLetters = [System.IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name.Substring(0, 1).ToUpper() }
        $freeLetter = (69..90 | ForEach-Object { [string][char]$_ } | Where-Object { $_ -notin $usedLetters }) | Select-Object -First 1

        if (-not $freeLetter) {
            & $log "Brak dostepnych wolnych liter dysku w systemie." "ERROR"
            return $null
        }

        # Krok 1: Sprawdzenie stanu zainicjalizowania dysku (GPT/MBR/RAW)
        $diskObj = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
        if ($diskObj -and $diskObj.PartitionStyle -eq 'RAW') {
            & $log "Dysk fizyczny $DiskNumber jest w stanie RAW (niezainicjalizowany). Inicjalizowanie tablicy partycji GPT..." "INFO"
            try {
                Initialize-Disk -Number $DiskNumber -PartitionStyle GPT -ErrorAction Stop | Out-Null
            } catch {
                & $log "Inicjalizacja GPT zwrocila blad ($($_.Exception.Message)). Proba inicjalizacji MBR..." "WARN"
                Initialize-Disk -Number $DiskNumber -PartitionStyle MBR -ErrorAction Stop | Out-Null
            }
            Start-Sleep -Milliseconds 1000
            try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
        }

        # Krok 2: Sprawdzenie istniejacych partycji na dysku fizycznym w czasie rzeczywistym
        $existingParts = Get-Partition -DiskNumber $DiskNumber -ErrorAction SilentlyContinue | Where-Object { $_.Type -ne 'Reserved' }

        $targetPart = $null
        if ($existingParts -and $existingParts.Count -gt 0) {
            if ($PartitionNumber -gt 0) {
                $targetPart = $existingParts | Where-Object { $_.PartitionNumber -eq $PartitionNumber -and -not $_.DriveLetter } | Select-Object -First 1
            }
            if (-not $targetPart) {
                $targetPart = $existingParts | Where-Object { -not $_.DriveLetter } | Select-Object -First 1
            }
        }

        # Krok 3: Jesli istnieje fizyczna partycja bez litery, sprobuj przypisac jej litere
        if ($targetPart) {
            & $log "Znaleziono istniejaca partycje $($targetPart.PartitionNumber) na dysku $DiskNumber. Przypisywanie wolnej litery $freeLetter`:..." "INFO"
            try {
                Set-Partition -DiskNumber $DiskNumber -PartitionNumber $targetPart.PartitionNumber -NewDriveLetter ([char]$freeLetter) -ErrorAction Stop | Out-Null
                Start-Sleep -Milliseconds 600
                try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
                & $log "Przypisano litere $freeLetter`: do partycji $($targetPart.PartitionNumber) pomyslnie." "OK"
                return [string]"$freeLetter`:"
            } catch {
                & $log "Nie udalo sie przypisac litery do istniejacej partycji ($($_.Exception.Message)). Tworzenie nowej partycji..." "WARN"
            }
        }

        # Krok 4: Brak partycji zdatnej do uzytku - utworzenie nowej partycji na pelnym rozmiarze
        & $log "Tworzenie nowej partycji na pelnej przestrzeni dysku $DiskNumber (litera: $freeLetter`:)..." "INFO"
        try {
            $p = New-Partition -DiskNumber $DiskNumber -UseMaximumSize -DriveLetter ([char]$freeLetter) -ErrorAction Stop
        } catch {
            & $log "Proba utworzenia partycji z automatycznym przydzieleniem litery ($($_.Exception.Message))..." "WARN"
            $p = New-Partition -DiskNumber $DiskNumber -UseMaximumSize -AssignDriveLetter -ErrorAction Stop
            Start-Sleep -Milliseconds 600
            if ($p.DriveLetter) {
                $freeLetter = [string]$p.DriveLetter
            }
        }
        Start-Sleep -Milliseconds 1000
        try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

        & $log "Formatowanie nowej partycji jako $FileSystem (Etykieta: '$Label'). Trwa formatowanie nosnika..." "INFO"
        $null = Format-Volume -DriveLetter ([char]$freeLetter) -FileSystem $FileSystem -NewFileSystemLabel $Label -Force -Confirm:$false -ErrorAction Stop
        Start-Sleep -Milliseconds 600
        try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

        & $log "Dysk $DiskNumber zostal pomyslnie przygotowany z litera $freeLetter`:." "OK"
        return [string]"$freeLetter`:"
    } catch {
        & $log "Metoda standardowa przygotowania dysku zwrocila: $($_.Exception.Message). Proba awaryjna przez diskpart (VDS)..." "WARN"
        try {
            $usedLetters = [System.IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name.Substring(0, 1).ToUpper() }
            $freeLetter = (69..90 | ForEach-Object { [string][char]$_ } | Where-Object { $_ -notin $usedLetters }) | Select-Object -First 1
            if (-not $freeLetter) { return $null }

            $dpScript = "select disk $DiskNumber`r`nclean`r`nconvert gpt`r`ncreate partition primary`r`nformat fs=$FileSystem quick label=`"$Label`"`r`nassign letter=$freeLetter`r`nrescan"
            $dpOut = $dpScript | diskpart.exe
            Start-Sleep -Milliseconds 1500
            try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

            if (Test-Path "$freeLetter`:\") {
                & $log "Dysk $DiskNumber zostal pomyslnie przygotowany przez diskpart z litera $freeLetter`:." "OK"
                return [string]"$freeLetter`:"
            } else {
                & $log "Blad przygotowania dysku $DiskNumber`: $($_.Exception.Message)" "ERROR"
                return $null
            }
        } catch {
            & $log "Procedura diskpart rowniez zwrocila blad: $($_.Exception.Message)" "ERROR"
            return $null
        }
    }
}

function Clear-StorageDisk {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$DiskNumber,

        [switch]$RemoveData,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad uprawnien: Wymagane sa uprawnienia administratora do usuniecia partycji dysku." "ERROR"
        return $false
    }

    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    $sysDiskIndices = [System.Collections.Generic.HashSet[int]]::new()
    try {
        $bootParts = Get-Partition | Where-Object { $_.IsBoot -or $_.IsSystem -or ($_.DriveLetter -and $_.DriveLetter.ToString().ToUpper() -eq $sysDrive) }
        foreach ($bp in $bootParts) { [void]$sysDiskIndices.Add([int]$bp.DiskNumber) }
    } catch {}

    try {
        $cPart = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$sysDrive`:'" -ErrorAction SilentlyContinue
        if ($cPart) {
            $parts = Get-CimAssociatedInstance -InputObject $cPart -ResultClassName Win32_DiskPartition -ErrorAction SilentlyContinue
            foreach ($p in $parts) {
                $drives = Get-CimAssociatedInstance -InputObject $p -ResultClassName Win32_DiskDrive -ErrorAction SilentlyContinue
                foreach ($d in $drives) { [void]$sysDiskIndices.Add([int]$d.Index) }
            }
        }
    } catch {}

    if ($sysDiskIndices.Contains($DiskNumber)) {
        & $log "KRYTYCZNA BLOKADA SECOPS: Dysk $DiskNumber zawiera partycje systemowa ($sysDrive`:). Usuniecie partycji zostalo zablokowane!" "ERROR"
        return $false
    }

    # Weryfikacja stanu dysku przed operacja
    $targetDisk = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
    if (-not $targetDisk) {
        try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
        $targetDisk = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
    }

    if ($targetDisk) {
        if ($targetDisk.Size -le 0 -or $targetDisk.OperationalStatus -eq 'No Media') {
            & $log "Blad nosnika: Dysk $DiskNumber zglasza rozmiar 0 bajtow (brak wlozonej karty w czytniku lub brak nosnika)." "ERROR"
            return $false
        }

        if ($targetDisk.PartitionStyle -eq 'RAW' -or $targetDisk.NumberOfPartitions -eq 0) {
            & $log "Dysk fizyczny $DiskNumber jest juz w stanie surowym (RAW) - brak istniejacych partycji do usuniecia." "OK"
            return $true
        }
    }

    try {
        & $log "Usuwanie wszystkich partycji z dysku fizycznego $DiskNumber..." "INFO"
        $cleared = $false

        # Proba 1: Metoda natywna modulu Storage (MSFT_Disk)
        if ($targetDisk) {
            if ($targetDisk.IsOffline) {
                Set-Disk -Number $DiskNumber -IsOffline $false -ErrorAction SilentlyContinue
            }
            if ($targetDisk.IsReadOnly) {
                Set-Disk -Number $DiskNumber -IsReadOnly $false -ErrorAction SilentlyContinue
            }
            try {
                Clear-Disk -Number $DiskNumber -RemoveData:$RemoveData -RemoveOEM -Confirm:$false -ErrorAction Stop | Out-Null
                $cleared = $true
            } catch {
                & $log "Metoda Clear-Disk zwrocila: $($_.Exception.Message). Przelaczanie na procedure awaryjna diskpart..." "WARN"
            }
        }

        # Proba 2: Niezawodny fallback VDS (diskpart) dla mostkow USB i kontrolerow spoza MSFT_Disk
        if (-not $cleared) {
            & $log "Wykonywanie czyszczenia dysku $DiskNumber przez silnik diskpart (VDS)..." "INFO"
            $dpScript = "select disk $DiskNumber`r`nclean`r`nrescan"
            $dpOut = $dpScript | diskpart.exe
            Start-Sleep -Milliseconds 1000
            $dpCleanSuccess = ($dpOut -match 'succeeded|pomyslnie|czyscil')
            if ($dpCleanSuccess -or $LASTEXITCODE -eq 0) {
                $cleared = $true
            } else {
                & $log "DiskPart zwrocil: $($dpOut -join ' ')" "WARN"
            }
        }

        Start-Sleep -Milliseconds 600
        try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}

        if ($cleared) {
            & $log "Wszystkie partycje z dysku $DiskNumber zostaly usuniete pomyslnie (dysk czysty/RAW)." "OK"
            return $true
        } else {
            & $log "Nie udalo sie usunac partycji dysku $DiskNumber ani przez Storage, ani przez diskpart." "ERROR"
            return $false
        }
    } catch {
        $errText = $_.ToString()
        if ($errText -match 'not been initialized' -or $errText -match 'niezainicjowany' -or $errText -match 'nie zostal zainicjowany') {
            & $log "Dysk fizyczny $DiskNumber nie posiada tablicy partycji (jest juz czysty/RAW)." "OK"
            return $true
        }
        & $log "Blad podczas usuwania partycji z dysku $DiskNumber`: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Start-BitLockerCryptoShred {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$DriveLetter,

        [bool]$FullDisk = $true,

        [bool]$FormatAfter = $true,

        [string]$FileSystem = "NTFS",

        [string]$NewVolumeLabel = "Tested",

        [scriptblock]$ProgressCallback = $null,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    $prog = {
        param($percent, $status)
        if ($ProgressCallback) { & $ProgressCallback $percent $status }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad SecOps: Operacje BitLocker i niszczenie dyskow wymagaja uprawnien Administratora." "ERROR"
        return $false
    }

    $dl = $DriveLetter.TrimEnd(':').ToUpper()
    $mountPoint = "$dl`:"
    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()

    if ($dl -eq $sysDrive) {
        & $log "KRYTYCZNA BLOKADA SECOPS: Dysk $mountPoint jest dyskiem systemowym Windows! Operacja przerwana." "ERROR"
        return $false
    }

    $targetDiskNum = $null
    try {
        $part = Get-Partition -DriveLetter $dl -ErrorAction Stop
        if ($part.IsBoot -or $part.IsSystem) {
            & $log "KRYTYCZNA BLOKADA SECOPS: Wybrana partycja $mountPoint posiada flage Boot/System! Operacja przerwana." "ERROR"
            return $false
        }
        $targetDiskNum = $part.DiskNumber
    } catch {
        & $log "Nie udalo sie zweryfikowac partycji dla dysku $mountPoint`: $_" "ERROR"
        return $false
    }

    & $log "Rozpoczynanie procedury Crypto-Shredding dla woluminu $mountPoint..." "INFO"
    & $prog 0 "Inicjalizacja BitLocker..."

    $statusMap = @{
        0 = 'FullyDecrypted'
        1 = 'FullyEncrypted'
        2 = 'EncryptionInProgress'
        3 = 'DecryptionInProgress'
        4 = 'EncryptionSuspended'
        5 = 'DecryptionSuspended'
        6 = 'FullyEncryptedWipeInProgress'
        7 = 'FullyEncryptedWipeSuspended'
    }

    $getBitLockerPollState = {
        param([string]$mp, [string]$devId)

        $lastErr = ""
        $blErr = $null
        $blVol = Get-BitLockerVolume -MountPoint $mp -ErrorVariable blErr -ErrorAction SilentlyContinue
        if ($blVol) {
            $ls = "$($blVol.LockStatus)"
            $vs = if ($null -ne $blVol.VolumeStatus) { "$($blVol.VolumeStatus)" } else { $null }
            if ($ls -eq 'Locked' -or $vs) {
                return [PSCustomObject]@{
                    Success              = $true
                    LockStatus           = $ls
                    VolumeStatus         = $vs
                    EncryptionPercentage = if ($null -ne $blVol.EncryptionPercentage) { [double]$blVol.EncryptionPercentage } else { 0.0 }
                    Source               = 'BitLockerModule'
                    ErrorMsg             = ''
                }
            }
        }
        if ($blErr -and $blErr.Count -gt 0) {
            $lastErr = ($blErr | ForEach-Object { $_.Exception.Message }) -join '; '
        }

        # Fallback: bezposrednie zapytanie CIM Win32_EncryptableVolume (omija MSFT_Volume i GetKeyProtectors)
        try {
            $wmiFilter = if ($devId) { "DeviceID='$($devId.Replace('\', '\\'))'" } else { "DriveLetter='$mp'" }
            $wmiVol = Get-CimInstance -Namespace "root\CIMV2\Security\MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume -Filter $wmiFilter -ErrorAction Stop | Select-Object -First 1
            if (-not $wmiVol -and $devId) {
                $wmiVol = Get-CimInstance -Namespace "root\CIMV2\Security\MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume -Filter "DriveLetter='$mp'" -ErrorAction SilentlyContinue | Select-Object -First 1
            }

            if ($wmiVol) {
                $lockRes = Invoke-CimMethod -InputObject $wmiVol -MethodName GetLockStatus -ErrorAction Stop
                if ($lockRes.ReturnValue -eq 0) {
                    $lsStr = if ($lockRes.LockStatus -eq 1) { 'Locked' } else { 'Unlocked' }
                    if ($lsStr -eq 'Locked') {
                        return [PSCustomObject]@{
                            Success              = $true
                            LockStatus           = 'Locked'
                            VolumeStatus         = $null
                            EncryptionPercentage = 0.0
                            Source               = 'Win32_EncryptableVolume'
                            ErrorMsg             = ''
                        }
                    }

                    $convRes = Invoke-CimMethod -InputObject $wmiVol -MethodName GetConversionStatus -ErrorAction Stop
                    if ($convRes.ReturnValue -eq 0) {
                        $convCode = [int]$convRes.ConversionStatus
                        $vsStr = if ($statusMap.ContainsKey($convCode)) { $statusMap[$convCode] } else { "Unknown($convCode)" }
                        $pctVal = if ($null -ne $convRes.EncryptionPercentage) { [double]$convRes.EncryptionPercentage } else { 0.0 }
                        return [PSCustomObject]@{
                            Success              = $true
                            LockStatus           = 'Unlocked'
                            VolumeStatus         = $vsStr
                            EncryptionPercentage = $pctVal
                            Source               = 'Win32_EncryptableVolume'
                            ErrorMsg             = ''
                        }
                    } else {
                        $lastErr = "Win32_EncryptableVolume::GetConversionStatus zwrocil kod 0x{0:X8}" -f [uint32]$convRes.ReturnValue
                    }
                } else {
                    $lastErr = "Win32_EncryptableVolume::GetLockStatus zwrocil kod 0x{0:X8}" -f [uint32]$lockRes.ReturnValue
                }
            } else {
                if (-not $lastErr) { $lastErr = "Brak obiektu Win32_EncryptableVolume dla woluminu $mp" }
            }
        } catch {
            $lastErr = "$lastErr | CIM Fallback: $($_.Exception.Message)".Trim(' |')
        }

        return [PSCustomObject]@{
            Success              = $false
            LockStatus           = $null
            VolumeStatus         = $null
            EncryptionPercentage = 0.0
            Source               = 'None'
            ErrorMsg             = $lastErr
        }
    }

    $blInitErr = $null
    $bl = Get-BitLockerVolume -MountPoint $mountPoint -ErrorVariable blInitErr -ErrorAction SilentlyContinue
    if (-not $bl) {
        $initState = & $getBitLockerPollState $mountPoint $null
        if (-not $initState.Success) {
            $errDetails = if ($initState.ErrorMsg) { " Szczegoly: $($initState.ErrorMsg)" } else { "" }
            & $log "Nie mozna odczytac stanu BitLocker dla dysku $mountPoint. Sprawdz czy usluga BitLocker jest uruchomiona.$errDetails" "ERROR"
            return $false
        }
        $bl = [PSCustomObject]@{
            LockStatus           = $initState.LockStatus
            VolumeStatus         = $initState.VolumeStatus
            EncryptionPercentage = $initState.EncryptionPercentage
            CapacityGB           = 0
        }
    }

    if ("$($bl.LockStatus)" -eq 'Locked') {
        & $log "Wolumin $mountPoint jest zablokowany przez BitLocker (Locked). Odblokuj wolumin lub zaznacz opcje usuniecia partycji przed Crypto-Shreddingiem." "ERROR"
        return $false
    }

    $expectedDeviceId = $null
    try {
        $wmiInit = Get-CimInstance -Namespace "root\CIMV2\Security\MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume -Filter "DriveLetter='$mountPoint'" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($wmiInit) { $expectedDeviceId = $wmiInit.DeviceID }
    } catch {}

    if ($bl.VolumeStatus -eq 'FullyEncrypted') {
        & $log "Wolumin $mountPoint jest juz w 100% zaszyfrowany." "INFO"
        & $prog 100 "Wolumin w pelni zaszyfrowany."
    } else {
        $recoveryPassword = $null
        if ($bl.KeyProtector) {
            $existingRp = $bl.KeyProtector | Where-Object { "$($_.KeyProtectorType)" -eq 'RecoveryPassword' -and $_.RecoveryPassword } | Select-Object -First 1
            if ($existingRp) { $recoveryPassword = $existingRp.RecoveryPassword }
        }

        if ($bl.VolumeStatus -eq 'FullyDecrypted' -or $bl.VolumeStatus -eq 'DecryptionInProgress') {
            & $log "Aktywowanie pelnego szyfrowania woluminu (XTS-AES 256, FullDisk: $FullDisk)..." "INFO"
            $usedSpaceOnly = (-not $FullDisk)
            try {
                $enableRes = Enable-BitLocker -MountPoint $mountPoint `
                                              -EncryptionMethod XtsAes256 `
                                              -UsedSpaceOnly:$usedSpaceOnly `
                                              -RecoveryPasswordProtector `
                                              -ErrorAction Stop
                if ($enableRes -and $enableRes.KeyProtector) {
                    $newRp = $enableRes.KeyProtector | Where-Object { "$($_.KeyProtectorType)" -eq 'RecoveryPassword' -and $_.RecoveryPassword } | Select-Object -First 1
                    if ($newRp) { $recoveryPassword = $newRp.RecoveryPassword }
                }
                & $log "BitLocker zostal aktywowany. Utworzono tymczasowy klucz odzyskiwania." "OK"
            } catch {
                & $log "Proba aktywacji przez cmdlet zwrocila: $_. Uruchamianie procedury manage-bde..." "WARN"
                $mbArgs = if ($FullDisk) { @("-on", $mountPoint, "-em", "xts_aes256", "-rp") } else { @("-on", $mountPoint, "-used", "-em", "xts_aes256", "-rp") }
                $p = Start-Process -FilePath "manage-bde.exe" -ArgumentList $mbArgs -Wait -NoNewWindow -PassThru
                if ($p.ExitCode -ne 0) {
                    & $log "Nie udalo sie aktywowac BitLockera na dysku $mountPoint (Kod wyjscia manage-bde: $($p.ExitCode))." "ERROR"
                    return $false
                }
                & $log "BitLocker zostal aktywowany poprzez manage-bde." "OK"
            }
        } elseif ($bl.VolumeStatus -eq 'EncryptionSuspended') {
            & $log "Wykryto wstrzymane szyfrowanie (EncryptionSuspended) na dysku $mountPoint. Wznawianie..." "WARN"
            try {
                Resume-BitLocker -MountPoint $mountPoint -ErrorAction Stop | Out-Null
            } catch {
                $pRes = Start-Process -FilePath "manage-bde.exe" -ArgumentList @("-resume", $mountPoint) -Wait -NoNewWindow -PassThru
                if ($pRes.ExitCode -ne 0) {
                    & $log "Nie udalo sie wznowic szyfrowania na dysku $mountPoint`: $_" "ERROR"
                    return $false
                }
            }
        }

        # Pobierz klucz odzyskiwania do pamieci sesji na wypadek chwilowego resetu i zablokowania woluminu
        if ([string]::IsNullOrWhiteSpace($recoveryPassword)) {
            try {
                $blWithRp = Get-BitLockerVolume -MountPoint $mountPoint -ErrorAction SilentlyContinue
                if ($blWithRp -and $blWithRp.KeyProtector) {
                    $rpObj = $blWithRp.KeyProtector | Where-Object { "$($_.KeyProtectorType)" -eq 'RecoveryPassword' -and $_.RecoveryPassword } | Select-Object -First 1
                    if ($rpObj) { $recoveryPassword = $rpObj.RecoveryPassword }
                }
            } catch {}
        }

        & $log "Trwa szyfrowanie sektorow nośnika. Monitorowanie postepu w czasie rzeczywistym..." "INFO"
        $done = $false
        $lastLogPct = -1
        $lastKnownPct = 0.0
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $initialPct = if ($bl -and $null -ne $bl.EncryptionPercentage) { [double]$bl.EncryptionPercentage } else { 0.0 }
        $smoothedSpeedMBs = 0.0
        $consecutiveFailures = 0
        $maxConsecutiveFailures = 15
        $suspendResumeAttempts = 0
        $unlockAttempts = 0
        $maxUnlockAttempts = 15

        $totalSizeBytes = 0.0
        try {
            $pObj = Get-Partition -DriveLetter $dl -ErrorAction SilentlyContinue
            if ($pObj -and $pObj.Size -gt 0) { $totalSizeBytes = [double]$pObj.Size }
        } catch {}
        if ($totalSizeBytes -le 0 -and $bl -and $bl.CapacityGB -gt 0) {
            $totalSizeBytes = [double]($bl.CapacityGB * 1GB)
        }
        if ($totalSizeBytes -le 0) {
            try {
                $dInfo = [System.IO.DriveInfo]::new($dl)
                if ($dInfo.TotalSize -gt 0) { $totalSizeBytes = [double]$dInfo.TotalSize }
            } catch {}
        }

        while (-not $done) {
            Start-Sleep -Seconds 2
            $pollState = & $getBitLockerPollState $mountPoint $expectedDeviceId

            if (-not $pollState.Success) {
                $consecutiveFailures++
                $errDetail = if ($pollState.ErrorMsg) { $pollState.ErrorMsg } else { "Brak odpowiedzi z WMI/BitLocker" }

                if ($consecutiveFailures -eq 1 -or ($consecutiveFailures % 5) -eq 0) {
                    & $log "Chwilowy problem z odczytem statusu woluminu $mountPoint (proba $consecutiveFailures/$maxConsecutiveFailures): $errDetail" "WARN"
                }
                & $prog ([Math]::Max(0, $lastLogPct)) "Ponawianie odczytu statusu ($consecutiveFailures/$maxConsecutiveFailures)..."

                if ($consecutiveFailures -eq 3 -or $consecutiveFailures -eq 8) {
                    try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
                }

                if ($consecutiveFailures -ge $maxConsecutiveFailures) {
                    $partStillThere = $false
                    $diskStatusMsg = ""
                    try {
                        $checkPart = Get-Partition -DriveLetter $dl -ErrorAction SilentlyContinue
                        if ($checkPart) { $partStillThere = $true }
                        if ($null -ne $targetDiskNum) {
                            $checkDisk = Get-Disk -Number $targetDiskNum -ErrorAction SilentlyContinue
                            if ($checkDisk) {
                                $diskStatusMsg = "Stan dysku fizycznego $targetDiskNum`: $($checkDisk.OperationalStatus), Health: $($checkDisk.HealthStatus)."
                            } else {
                                $diskStatusMsg = "Dysk fizyczny $targetDiskNum zostal odlaczony z magistrali systemu."
                            }
                        }
                    } catch {}

                    if (-not $partStillThere) {
                        & $log "Wolumin $mountPoint przestal byc widoczny w systemie (mozliwy reset kontrolera NVMe, przegrzanie lub rozlaczenie mostka USB). $diskStatusMsg" "ERROR"
                    } else {
                        & $log "Przekroczono limit prob odczytu statusu BitLocker dla $mountPoint. Ostatni blad: $errDetail $diskStatusMsg" "ERROR"
                    }
                    break
                }
                continue
            }

            if ($consecutiveFailures -gt 0) {
                & $log "Przywrocono komunikacje z woluminem $mountPoint po $consecutiveFailures nieudanych probach (zrodlo: $($pollState.Source)). Kontynuowanie..." "OK"
                $consecutiveFailures = 0
            }

            if ($pollState.LockStatus -eq 'Locked') {
                if ([string]::IsNullOrWhiteSpace($recoveryPassword)) {
                    & $log "Wolumin $mountPoint zostal zablokowany (Locked) w trakcie szyfrowania (brak klucza odzyskiwania w biezacej sesji)." "ERROR"
                    break
                }

                $unlockAttempts++
                if ($unlockAttempts -gt $maxUnlockAttempts) {
                    & $log "Przekroczono limit automatycznych odblokowan ($maxUnlockAttempts) dla woluminu $mountPoint po powtarzajacych sie resetach kontrolera/USB." "ERROR"
                    break
                }

                & $log ("Wykryto zablokowanie woluminu $mountPoint (Locked) przy {0:N1}% po resecie kontrolera/USB. Automatyczne odblokowanie ({1}/{2})..." -f $lastKnownPct, $unlockAttempts, $maxUnlockAttempts) "WARN"
                & $prog ([Math]::Max(0, $lastLogPct)) "Odblokowywanie woluminu po resecie ($unlockAttempts/$maxUnlockAttempts)..."
                Start-Sleep -Seconds 1

                $unlocked = $false
                $unlockErrMsg = ""
                try {
                    Unlock-BitLocker -MountPoint $mountPoint -RecoveryPassword $recoveryPassword -ErrorAction Stop | Out-Null
                    $unlocked = $true
                } catch {
                    $unlockErrMsg = $_.Exception.Message
                    try {
                        $wmiFilterUnlock = if ($expectedDeviceId) { "DeviceID='$($expectedDeviceId.Replace('\', '\\'))'" } else { "DriveLetter='$mountPoint'" }
                        $wmiLockVol = Get-CimInstance -Namespace "root\CIMV2\Security\MicrosoftVolumeEncryption" -ClassName Win32_EncryptableVolume -Filter $wmiFilterUnlock -ErrorAction Stop | Select-Object -First 1
                        if ($wmiLockVol) {
                            $uRes = Invoke-CimMethod -InputObject $wmiLockVol -MethodName UnlockWithNumericalPassword -Arguments @{ NumericalPassword = $recoveryPassword } -ErrorAction Stop
                            if ($uRes.ReturnValue -eq 0) { $unlocked = $true }
                            else { $unlockErrMsg = "CIM UnlockWithNumericalPassword zwrocil kod 0x{0:X8}" -f [uint32]$uRes.ReturnValue }
                        }
                    } catch {
                        $unlockErrMsg = "$unlockErrMsg | $($_.Exception.Message)".Trim(' |')
                    }

                    if (-not $unlocked) {
                        $pUnlock = Start-Process -FilePath "manage-bde.exe" -ArgumentList @("-unlock", $mountPoint, "-RecoveryPassword", $recoveryPassword) -Wait -NoNewWindow -PassThru
                        if ($pUnlock.ExitCode -eq 0) {
                            $unlocked = $true
                        } else {
                            $unlockErrMsg = "$unlockErrMsg | manage-bde -unlock ExitCode: $($pUnlock.ExitCode)".Trim(' |')
                        }
                    }
                }

                if ($unlocked) {
                    & $log "Wolumin $mountPoint zostal pomyslnie odblokowany kluczem odzyskiwania. Wznawianie szyfrowania..." "OK"
                    try { Resume-BitLocker -MountPoint $mountPoint -ErrorAction SilentlyContinue | Out-Null } catch {}
                    continue
                } else {
                    & $log "Nie udalo sie automatycznie odblokowac woluminu $mountPoint`: $unlockErrMsg" "ERROR"
                    break
                }
            }

            $rawPct = [double]$pollState.EncryptionPercentage
            if ($rawPct -gt ($lastKnownPct + 0.1)) {
                $suspendResumeAttempts = 0
            }
            $lastKnownPct = $rawPct
            $intPct = [int][Math]::Floor($rawPct)
            $elapsedSec = $sw.Elapsed.TotalSeconds
            $deltaPct = $rawPct - $initialPct

            $speedText = "kalkulacja..."
            $etaText = "szacowanie..."

            if ($deltaPct -gt 0.001 -and $elapsedSec -ge 3 -and $totalSizeBytes -gt 0) {
                $processedBytes = ($deltaPct / 100.0) * $totalSizeBytes
                $currentSpeed = ($processedBytes / 1MB) / $elapsedSec

                if ($smoothedSpeedMBs -le 0) {
                    $smoothedSpeedMBs = $currentSpeed
                } else {
                    $smoothedSpeedMBs = ($smoothedSpeedMBs * 0.7) + ($currentSpeed * 0.3)
                }

                if ($smoothedSpeedMBs -ge 1000) {
                    $speedText = "{0:N2} GB/s" -f ($smoothedSpeedMBs / 1024)
                } else {
                    $speedText = "{0:N1} MB/s" -f $smoothedSpeedMBs
                }

                $remainingBytes = [Math]::Max(0.0, ((100.0 - $rawPct) / 100.0) * $totalSizeBytes)
                if ($smoothedSpeedMBs -gt 0) {
                    $remainingSec = [math]::Round(($remainingBytes / 1MB) / $smoothedSpeedMBs)
                    if ($remainingSec -ge 3600) {
                        $h = [int]($remainingSec / 3600)
                        $m = [int](($remainingSec % 3600) / 60)
                        $etaText = "{0}h {1:D2}m" -f $h, $m
                    } elseif ($remainingSec -ge 60) {
                        $m = [int]($remainingSec / 60)
                        $s = [int]($remainingSec % 60)
                        $etaText = "{0}m {1:D2}s" -f $m, $s
                    } else {
                        $etaText = "{0}s" -f [int]$remainingSec
                    }
                }
            }

            $statusMsg = "Szyfrowanie: {0:N1}% | Predkosc: {1} | ETA: {2}" -f $rawPct, $speedText, $etaText
            & $prog $intPct $statusMsg

            if ($intPct -ne $lastLogPct) {
                $lastLogPct = $intPct
                & $log ("Postep szyfrowania $mountPoint`: {0:N1}% | Predkosc: {1} | Pozostalo: {2} ($($pollState.VolumeStatus))" -f $rawPct, $speedText, $etaText) "INFO"
            }

            if ($pollState.VolumeStatus -eq 'FullyEncrypted' -or $rawPct -ge 100) {
                $done = $true
                & $prog 100 "Szyfrowanie zakonczone w 100%."
                & $log "Pelne szyfrowanie woluminu $mountPoint osiagnelo 100%." "OK"
            } elseif ($pollState.VolumeStatus -eq 'EncryptionSuspended') {
                $suspendResumeAttempts++
                if ($suspendResumeAttempts -le 3) {
                    & $log "Wykryto wstrzymanie szyfrowania (EncryptionSuspended) przy $rawPct%. Proba wznowienia ($suspendResumeAttempts/3)..." "WARN"
                    try {
                        Resume-BitLocker -MountPoint $mountPoint -ErrorAction Stop | Out-Null
                    } catch {
                        Start-Process -FilePath "manage-bde.exe" -ArgumentList @("-resume", $mountPoint) -Wait -NoNewWindow | Out-Null
                    }
                } else {
                    & $log "Szyfrowanie pozostaje wstrzymane (EncryptionSuspended) po probach wznowienia — mozliwy blad zapisu I/O lub uszkodzone sektory na nosniku." "ERROR"
                    break
                }
            } elseif ($pollState.VolumeStatus -eq 'DecryptionInProgress' -or $pollState.VolumeStatus -eq 'FullyDecrypted') {
                & $log "Wykryto zatrzymanie szyfrowania lub proces odszyfrowywania ($($pollState.VolumeStatus))." "WARN"
                break
            }
        }

        if (-not $done) {
            & $log "Szyfrowanie nie zostalo ukonczone pomyslnie." "ERROR"
            return $false
        }
    }

    if ($FormatAfter) {
        & $log "Wykonywanie operacji Crypto-Shredding: niszczenie naglowka i kluczy BitLocker..." "INFO"
        & $prog 100 "Formatowanie i uniewaznienie kluczy..."

        try {
            $fmt = Format-Volume -DriveLetter $dl -FileSystem $FileSystem -NewFileSystemLabel $NewVolumeLabel -Force -Full:$false -ErrorAction Stop
            & $log "Sukces: Wolumin $mountPoint zostal pomyslnie sformatowany jako $FileSystem (Etykieta: '$NewVolumeLabel')." "OK"
            & $log "Poprzednie dane zostaly bezpowrotnie zniszczone kryptograficznie (NIST SP 800-88 Crypto-Shred)." "OK"
            & $prog 100 "Zakonczono pomyslnie (Dysk wyczyszczony)."
            return $true
        } catch {
            & $log "Blad podczas formatowania dysku $mountPoint`: $_" "ERROR"
            return $false
        }
    }

    return $true
}

function Test-DiskSurfaceRead {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$DiskNumber,

        [int]$BlockSizeMB = 4,

        [scriptblock]$ProgressCallback = $null,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }
    $prog = {
        param($percent, $status)
        if ($ProgressCallback) { & $ProgressCallback $percent $status }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad SecOps: Skanowanie powierzchni dysku fizycznego wymaga uprawnien Administratora." "ERROR"
        return $null
    }

    $sysDiskIndices = Get-SystemDiskIndices
    if ($sysDiskIndices.Contains($DiskNumber)) {
        & $log "BLOKADA SECOPS: Dysk $DiskNumber jest dyskiem systemowym Windows! Skan fizyczny zablokowany." "ERROR"
        return $null
    }

    $diskObj = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
    if (-not $diskObj -or $diskObj.Size -le 0) {
        & $log "Nie mozna odczytac rozmiaru dysku fizycznego $DiskNumber lub brak nosnika." "ERROR"
        return $null
    }

    $totalBytes = [int64]$diskObj.Size
    $sectorSize = if ($diskObj.PhysicalSectorSize -ge 512) { [int64]$diskObj.PhysicalSectorSize } else { 4096 }
    $alignedTotalBytes = [int64]([Math]::Floor($totalBytes / $sectorSize) * $sectorSize)
    $totalGB = [Math]::Round($alignedTotalBytes / 1GB, 2)
    $chunkBytes = [Math]::Max(1, $BlockSizeMB) * 1MB
    $subChunkBytes = 64KB
    $devicePath = "\\.\PhysicalDrive$DiskNumber"

    [ToolboxEngine.RawDiskIO]::CancelRequested = $false
    & $log "Rozpoczynanie testu powierzchni (tylko odczyt) dla Dysku $DiskNumber ($($diskObj.FriendlyName), $totalGB GB)..." "INFO"
    & $prog 0 "Otwieranie urzadzenia $devicePath..."

    $handle = [ToolboxEngine.RawDiskIO]::OpenDevice($devicePath, $false)
    if (-not $handle -or $handle.IsInvalid) {
        $errCode = [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()
        $errMsg = ([System.ComponentModel.Win32Exception]::new($errCode)).Message
        & $log "Nie udalo sie otworzyc dysku $devicePath do odczytu (Kod $errCode`: $errMsg)." "ERROR"
        return $null
    }

    $buf = [ToolboxEngine.RawDiskIO]::AllocAlignedBuffer($chunkBytes)
    if ($buf -eq [IntPtr]::Zero) {
        $handle.Dispose()
        & $log "Blad alokacji bufora pamieci dla skanu powierzchni." "ERROR"
        return $null
    }

    $zoneErrors = New-Object int[] 10
    $zoneSlow = New-Object int[] 10
    $errorRegions = [System.Collections.Generic.List[PSCustomObject]]::new()
    $errorBlocks = 0
    $slowBlocks = 0
    $cancelled = $false
    $offset = [int64]0
    $swTotal = [System.Diagnostics.Stopwatch]::StartNew()
    $swUi = [System.Diagnostics.Stopwatch]::StartNew()
    $lastLogPct = -5

    try {
        while ($offset -lt $alignedTotalBytes) {
            if ([ToolboxEngine.RawDiskIO]::CancelRequested) {
                $cancelled = $true
                & $log "Test powierzchni Dysku $DiskNumber zostal przerwany przez uzytkownika przy $([Math]::Round($offset / 1GB, 2)) GB." "WARN"
                break
            }

            $remaining = $alignedTotalBytes - $offset
            $toRead = [int][Math]::Min([int64]$chunkBytes, $remaining)
            $toRead = [int]([Math]::Floor($toRead / $sectorSize) * $sectorSize)
            if ($toRead -le 0) { break }

            $zoneIdx = [Math]::Min(9, [int][Math]::Floor(($offset / [double]$alignedTotalBytes) * 10.0))

            [uint32]$bytesRead = 0
            $swBlock = [System.Diagnostics.Stopwatch]::StartNew()
            $err = [ToolboxEngine.RawDiskIO]::ReadBlock($handle, $offset, $buf, $toRead, [ref]$bytesRead)
            $swBlock.Stop()

            if ($err -ne 0 -or $bytesRead -lt $toRead) {
                # Zaglebienie na bloki 64 KB w celu dokladnego zlokalizowania uszkodzonych sektorow
                $subOff = $offset
                $endOff = $offset + $toRead
                while ($subOff -lt $endOff) {
                    if ([ToolboxEngine.RawDiskIO]::CancelRequested) { $cancelled = $true; break }
                    $subLen = [int][Math]::Min([int64]$subChunkBytes, ($endOff - $subOff))
                    $subLen = [int]([Math]::Floor($subLen / $sectorSize) * $sectorSize)
                    if ($subLen -le 0) { break }
                    [uint32]$subRead = 0
                    $subErr = [ToolboxEngine.RawDiskIO]::ReadBlock($handle, $subOff, $buf, $subLen, [ref]$subRead)
                    if ($subErr -ne 0 -or $subRead -lt $subLen) {
                        $errorBlocks++
                        $zoneErrors[$zoneIdx]++
                        $gbPos = [Math]::Round($subOff / 1GB, 3)
                        $lbaPos = [int64]($subOff / 512)
                        if ($errorRegions.Count -lt 200) {
                            $errorRegions.Add([PSCustomObject]@{ OffsetGB = $gbPos; LBA = $lbaPos; Zone = $zoneIdx; ErrorCode = $subErr })
                        }
                        if ($errorBlocks -le 20 -or ($errorBlocks % 25) -eq 0) {
                            & $log "BLAD ODCZYTU przy $gbPos GB (LBA $lbaPos, Strefa $($zoneIdx + 1)/10, kod Win32: $subErr)" "ERROR"
                        }
                    }
                    $subOff += $subLen
                }
            } elseif ($swBlock.ElapsedMilliseconds -ge 500) {
                $slowBlocks++
                $zoneSlow[$zoneIdx]++
            }

            $offset += $toRead

            if ($swUi.ElapsedMilliseconds -ge 300 -or $offset -ge $alignedTotalBytes) {
                $swUi.Restart()
                $pct = [Math]::Min(100.0, [Math]::Round(($offset / [double]$alignedTotalBytes) * 100.0, 1))
                $elapsedSec = [Math]::Max(0.1, $swTotal.Elapsed.TotalSeconds)
                $speedMBs = ($offset / 1MB) / $elapsedSec
                $remSec = if ($speedMBs -gt 0.1) { [int]((($alignedTotalBytes - $offset) / 1MB) / $speedMBs) } else { 0 }
                $etaStr = if ($remSec -ge 3600) { "{0}h {1:D2}m" -f [int]($remSec / 3600), [int](($remSec % 3600) / 60) } elseif ($remSec -ge 60) { "{0}m {1:D2}s" -f [int]($remSec / 60), [int]($remSec % 60) } else { "${remSec}s" }
                $scannedGB = [Math]::Round($offset / 1GB, 1)
                $statusText = "Skan powierzchni: $pct% ($scannedGB / $totalGB GB) | $([Math]::Round($speedMBs, 1)) MB/s | ETA: $etaStr | Bledy: $errorBlocks | Wolne: $slowBlocks"
                & $prog ([int][Math]::Floor($pct)) $statusText

                $intPct = [int][Math]::Floor($pct)
                if ($intPct -ge ($lastLogPct + 10) -and $intPct -lt 100) {
                    $lastLogPct = $intPct
                    & $log "Postep skanu powierzchni: $intPct% ($scannedGB / $totalGB GB, $([Math]::Round($speedMBs, 1)) MB/s, bledow: $errorBlocks)" "INFO"
                }
            }
        }
    } finally {
        [ToolboxEngine.RawDiskIO]::FreeAlignedBuffer($buf)
        $handle.Dispose()
    }

    # Podsumowanie 10 stref dysku oraz sugestia izolacji stref uszkodzonych
    $zoneSizeGB = [Math]::Round($totalGB / 10.0, 1)
    & $log "=== MAPA ZDROWIA POWIERZCHNI (10 stref po ~$zoneSizeGB GB) ===" "INFO"
    for ($z = 0; $z -lt 10; $z++) {
        $zStart = [Math]::Round($z * $zoneSizeGB, 1)
        $zEnd = [Math]::Round(($z + 1) * $zoneSizeGB, 1)
        $zState = if ($zoneErrors[$z] -gt 0) { "BLEDY: $($zoneErrors[$z])" } elseif ($zoneSlow[$z] -gt 0) { "WOLNE BLOKI: $($zoneSlow[$z])" } else { "OK" }
        $lvl = if ($zoneErrors[$z] -gt 0) { "ERROR" } elseif ($zoneSlow[$z] -gt 0) { "WARN" } else { "OK" }
        & $log ("Strefa {0,2} ({1} - {2} GB): {3}" -f ($z + 1), $zStart, $zEnd, $zState) $lvl
    }

    $suggestedSkipStartGB = 0.0
    $suggestedSkipEndGB = 0.0
    if (-not $cancelled -and $errorBlocks -gt 0) {
        $firstBadZone = -1
        $lastBadZone = -1
        for ($z = 0; $z -lt 10; $z++) {
            if ($zoneErrors[$z] -gt 0) {
                if ($firstBadZone -lt 0) { $firstBadZone = $z }
                $lastBadZone = $z
            }
        }
        # Jesli bledy sa skupione wylacznie na poczatku lub koncu dysku, zaproponuj bezpieczne pominiecie
        if ($firstBadZone -eq 0 -and $lastBadZone -lt 4) {
            $suggestedSkipStartGB = [Math]::Ceiling(($lastBadZone + 1) * ($totalGB / 10.0))
        } elseif ($firstBadZone -ge 6 -and $lastBadZone -eq 9) {
            $suggestedSkipEndGB = [Math]::Ceiling((10 - $firstBadZone) * ($totalGB / 10.0))
        }
    }

    if (-not $cancelled) {
        if ($errorBlocks -eq 0 -and $slowBlocks -eq 0) {
            & $prog 100 "Skan zakonczony: brak bledow odczytu."
            & $log "Skan powierzchni Dysku $DiskNumber zakonczony pomyslnie — brak uszkodzonych blokow." "OK"
        } else {
            & $prog 100 "Skan zakonczony: bledy=$errorBlocks, wolne=$slowBlocks"
            & $log "Wykryto lacznie: $errorBlocks uszkodzonych blokow (64 KB) oraz $slowBlocks spowolnionych blokow." "WARN"
            if ($suggestedSkipStartGB -gt 0 -or $suggestedSkipEndGB -gt 0) {
                & $log "Sugestia izolacji strefy: pomin poczatek=${suggestedSkipStartGB} GB, pomin koniec=${suggestedSkipEndGB} GB." "INFO"
            }
        }
    } else {
        & $prog 0 "Skan przerwany przez uzytkownika."
    }

    return [PSCustomObject]@{
        Completed            = (-not $cancelled)
        Cancelled            = $cancelled
        TotalGB              = $totalGB
        ErrorBlocks          = $errorBlocks
        SlowBlocks           = $slowBlocks
        ZoneErrors           = $zoneErrors
        ZoneSlow             = $zoneSlow
        SuggestedSkipStartGB = $suggestedSkipStartGB
        SuggestedSkipEndGB   = $suggestedSkipEndGB
        ErrorRegions         = $errorRegions
    }
}

function Start-DiskZeroFill {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$DiskNumber,

        [switch]$FormatAfter,

        [string]$FileSystem = "NTFS",

        [string]$NewVolumeLabel = "Tested",

        [scriptblock]$ProgressCallback = $null,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }
    $prog = {
        param($percent, $status)
        if ($ProgressCallback) { & $ProgressCallback $percent $status }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad SecOps: Zerowanie dysku wymaga uprawnien Administratora." "ERROR"
        return $false
    }

    $sysDiskIndices = Get-SystemDiskIndices
    if ($sysDiskIndices.Contains($DiskNumber)) {
        & $log "BLOKADA SECOPS: Dysk $DiskNumber jest dyskiem systemowym Windows! Zerowanie zablokowane." "ERROR"
        return $false
    }

    $healthBefore = Get-DiskHealthReport -DiskNumber $DiskNumber
    & $log "SMART PRZED zerowaniem: Stan=$($healthBefore.HealthStatus), R-Err=$($healthBefore.ReadErrors), W-Err=$($healthBefore.WriteErrors), Temp=$($healthBefore.Temperature)" "INFO"

    & $prog 0 "Czyszczenie tablicy partycji przed zerowaniem..."
    $cleared = Clear-StorageDisk -DiskNumber $DiskNumber -RemoveData -LogCallback $LogCallback
    if (-not $cleared) {
        & $log "Nie udalo sie odmontowac/wyczyscic partycji przed zerowaniem Dysku $DiskNumber." "ERROR"
        return $false
    }

    Start-Sleep -Milliseconds 800
    $diskObj = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
    if (-not $diskObj -or $diskObj.Size -le 0) {
        & $log "Nie mozna odczytac rozmiaru dysku $DiskNumber po wyczyszczeniu partycji." "ERROR"
        return $false
    }

    $totalBytes = [int64]$diskObj.Size
    $sectorSize = if ($diskObj.PhysicalSectorSize -ge 512) { [int64]$diskObj.PhysicalSectorSize } else { 4096 }
    $alignedTotalBytes = [int64]([Math]::Floor($totalBytes / $sectorSize) * $sectorSize)
    $totalGB = [Math]::Round($alignedTotalBytes / 1GB, 2)
    $chunkBytes = 4MB
    $subChunkBytes = 64KB
    $devicePath = "\\.\PhysicalDrive$DiskNumber"

    [ToolboxEngine.RawDiskIO]::CancelRequested = $false
    & $log "Rozpoczynanie pelnego zerowania (LBA 0 -> $totalGB GB) w celu wymuszenia realokacji sektorow..." "INFO"

    $handle = [ToolboxEngine.RawDiskIO]::OpenDevice($devicePath, $true)
    if (-not $handle -or $handle.IsInvalid) {
        $errCode = [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()
        $errMsg = ([System.ComponentModel.Win32Exception]::new($errCode)).Message
        & $log "Blad otwarcia $devicePath do zapisu (Kod $errCode`: $errMsg)." "ERROR"
        return $false
    }

    $buf = [ToolboxEngine.RawDiskIO]::AllocAlignedBuffer($chunkBytes)
    if ($buf -eq [IntPtr]::Zero) {
        $handle.Dispose()
        & $log "Blad alokacji bufora pamieci dla zerowania." "ERROR"
        return $false
    }

    $writeErrors = 0
    $cancelled = $false
    $offset = [int64]0
    $swTotal = [System.Diagnostics.Stopwatch]::StartNew()
    $swUi = [System.Diagnostics.Stopwatch]::StartNew()
    $lastLogPct = -5

    try {
        while ($offset -lt $alignedTotalBytes) {
            if ([ToolboxEngine.RawDiskIO]::CancelRequested) {
                $cancelled = $true
                & $log "Zerowanie Dysku $DiskNumber przerwane przez uzytkownika przy $([Math]::Round($offset / 1GB, 2)) GB." "WARN"
                break
            }

            $remaining = $alignedTotalBytes - $offset
            $toWrite = [int][Math]::Min([int64]$chunkBytes, $remaining)
            $toWrite = [int]([Math]::Floor($toWrite / $sectorSize) * $sectorSize)
            if ($toWrite -le 0) { break }

            [uint32]$written = 0
            $err = [ToolboxEngine.RawDiskIO]::WriteBlock($handle, $offset, $buf, $toWrite, [ref]$written)

            if ($err -ne 0 -or $written -lt $toWrite) {
                # Zapis w mniejszych blokach (64 KB -> sectorSize), aby kazdy uszkodzony sektor wywolal realokacje kontrolera
                $subOff = $offset
                $endOff = $offset + $toWrite
                while ($subOff -lt $endOff) {
                    if ([ToolboxEngine.RawDiskIO]::CancelRequested) { $cancelled = $true; break }
                    $subLen = [int][Math]::Min([int64]$subChunkBytes, ($endOff - $subOff))
                    $subLen = [int]([Math]::Floor($subLen / $sectorSize) * $sectorSize)
                    if ($subLen -le 0) { break }
                    [uint32]$subW = 0
                    $subErr = [ToolboxEngine.RawDiskIO]::WriteBlock($handle, $subOff, $buf, $subLen, [ref]$subW)
                    if ($subErr -ne 0 -or $subW -lt $subLen) {
                        # Zejscie do poziomu pojedynczego sektora
                        $secOff = $subOff
                        $secEnd = $subOff + $subLen
                        while ($secOff -lt $secEnd) {
                            [uint32]$secW = 0
                            $secErr = [ToolboxEngine.RawDiskIO]::WriteBlock($handle, $secOff, $buf, [int]$sectorSize, [ref]$secW)
                            if ($secErr -ne 0 -or $secW -lt $sectorSize) {
                                $writeErrors++
                                if ($writeErrors -le 20 -or ($writeErrors % 50) -eq 0) {
                                    $gbPos = [Math]::Round($secOff / 1GB, 3)
                                    $lbaPos = [int64]($secOff / 512)
                                    & $log "TWARDY BLAD ZAPISU przy $gbPos GB (LBA $lbaPos, kod Win32: $secErr)" "ERROR"
                                }
                            }
                            $secOff += $sectorSize
                        }
                    }
                    $subOff += $subLen
                }
            }

            $offset += $toWrite

            if ($swUi.ElapsedMilliseconds -ge 300 -or $offset -ge $alignedTotalBytes) {
                $swUi.Restart()
                $pct = [Math]::Min(100.0, [Math]::Round(($offset / [double]$alignedTotalBytes) * 100.0, 1))
                $elapsedSec = [Math]::Max(0.1, $swTotal.Elapsed.TotalSeconds)
                $speedMBs = ($offset / 1MB) / $elapsedSec
                $remSec = if ($speedMBs -gt 0.1) { [int]((($alignedTotalBytes - $offset) / 1MB) / $speedMBs) } else { 0 }
                $etaStr = if ($remSec -ge 3600) { "{0}h {1:D2}m" -f [int]($remSec / 3600), [int](($remSec % 3600) / 60) } elseif ($remSec -ge 60) { "{0}m {1:D2}s" -f [int]($remSec / 60), [int]($remSec % 60) } else { "${remSec}s" }
                $wipedGB = [Math]::Round($offset / 1GB, 1)
                & $prog ([int][Math]::Floor($pct)) "Zerowanie: $pct% ($wipedGB / $totalGB GB) | $([Math]::Round($speedMBs, 1)) MB/s | ETA: $etaStr | Bledy zapisu: $writeErrors"

                $intPct = [int][Math]::Floor($pct)
                if ($intPct -ge ($lastLogPct + 10) -and $intPct -lt 100) {
                    $lastLogPct = $intPct
                    & $log "Postep zerowania: $intPct% ($wipedGB / $totalGB GB, $([Math]::Round($speedMBs, 1)) MB/s, twarde bledy: $writeErrors)" "INFO"
                }
            }
        }

        [ToolboxEngine.RawDiskIO]::FlushDevice($handle)
    } finally {
        [ToolboxEngine.RawDiskIO]::FreeAlignedBuffer($buf)
        $handle.Dispose()
    }

    try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
    Start-Sleep -Milliseconds 1000

    $healthAfter = Get-DiskHealthReport -DiskNumber $DiskNumber
    & $log "SMART PO zerowaniu: Stan=$($healthAfter.HealthStatus), R-Err=$($healthAfter.ReadErrors), W-Err=$($healthAfter.WriteErrors), Temp=$($healthAfter.Temperature)" "INFO"

    if ($cancelled) {
        & $prog 0 "Zerowanie przerwane przez uzytkownika."
        return $false
    }

    if ($FormatAfter) {
        & $prog 100 "Tworzenie nowej partycji GPT i formatowanie ($FileSystem)..."
        $prepLetter = Mount-OrInitializeDisk -DiskNumber $DiskNumber -FileSystem $FileSystem -Label $NewVolumeLabel -LogCallback $LogCallback
        if (-not $prepLetter) {
            & $log "Zerowanie zakonczone, ale nie udalo sie utworzyc nowej partycji." "WARN"
        }
    }

    if ($writeErrors -eq 0) {
        & $prog 100 "Zerowanie zakonczone w 100% bez twardych bledow zapisu."
        & $log "Sukces: Pelne zerowanie Dysku $DiskNumber zakonczone bez twardych bledow zapisu." "OK"
        return $true
    } else {
        & $prog 100 "Zerowanie zakonczone z $writeErrors twardymi bledami zapisu."
        & $log "Uwaga: Dysk $DiskNumber zglosil $writeErrors nienaprawialnych bledow zapisu (prawdopodobna wyczerpana pula zapasowa lub awaria mechaniki)." "WARN"
        return $false
    }
}

function Repair-StorageVolumeSectors {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$DriveLetter,

        [scriptblock]$ProgressCallback = $null,

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }
    $prog = {
        param($percent, $status)
        if ($ProgressCallback) { & $ProgressCallback $percent $status }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad SecOps: Naprawa woluminu (chkdsk /r) wymaga uprawnien Administratora." "ERROR"
        return $false
    }

    $dl = $DriveLetter.TrimEnd(':').ToUpper()
    $mountPoint = "$dl`:"
    $sysDrive = $env:SystemDrive.TrimEnd(':').ToUpper()
    if ($dl -eq $sysDrive) {
        & $log "BLOKADA SECOPS: Dysk $mountPoint jest dyskiem systemowym Windows! Operacja przerwana." "ERROR"
        return $false
    }

    try {
        $part = Get-Partition -DriveLetter $dl -ErrorAction Stop
        if ($part.IsBoot -or $part.IsSystem) {
            & $log "BLOKADA SECOPS: Partycja $mountPoint ma flage Boot/System! Operacja przerwana." "ERROR"
            return $false
        }
    } catch {
        & $log "Nie znaleziono woluminu $mountPoint`: $_" "ERROR"
        return $false
    }

    & $prog 5 "Skanowanie spojnosci woluminu (Repair-Volume)..."
    & $log "Krok 1: Weryfikacja woluminu $mountPoint przez Repair-Volume -Scan..." "INFO"
    try {
        $rvRes = Repair-Volume -DriveLetter $dl -Scan -ErrorAction Stop
        & $log "Wynik Repair-Volume: $rvRes" "INFO"
    } catch {
        & $log "Repair-Volume zwrocil: $($_.Exception.Message). Przechodzenie do pelnego chkdsk /r..." "WARN"
    }

    & $prog 15 "Uruchamianie chkdsk $mountPoint /r /x (skan sektorow i oznaczanie `$BadClus)..."
    & $log "Krok 2: Uruchamianie chkdsk $mountPoint /r /x (moze potrwac od kilku minut do kilku godzin zaleznie od rozmiaru)..." "INFO"

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "cmd.exe"
    $psi.Arguments = "/c `"echo Y| chkdsk.exe $mountPoint /r /x 2>&1`""
    $psi.RedirectStandardOutput = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $proc = [System.Diagnostics.Process]::Start($psi)
    $lastPct = -1
    while (-not $proc.StandardOutput.EndOfStream) {
        $line = $proc.StandardOutput.ReadLine()
        if (-not [string]::IsNullOrWhiteSpace($line)) {
            $trimmed = $line.Trim()
            if ($trimmed -match '(\d{1,3})\s*%') {
                $pctVal = [Math]::Min(99, [int]$matches[1])
                if ($pctVal -ne $lastPct) {
                    $lastPct = $pctVal
                    & $prog $pctVal "chkdsk $mountPoint`: $trimmed"
                }
            } elseif ($trimmed -match 'bad sectors|uszkodzonych|repaired|naprawion|error|blad|Windows has|System Windows|KB in bad') {
                & $log "chkdsk: $trimmed" "INFO"
            }
        }
    }
    $proc.WaitForExit()

    if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 1 -or $proc.ExitCode -eq 2) {
        & $prog 100 "Naprawa woluminu $mountPoint zakonczona (kod chkdsk: $($proc.ExitCode))."
        & $log "chkdsk $mountPoint /r /x zakonczony (Kod wyjscia: $($proc.ExitCode))." "OK"
        return $true
    } else {
        & $prog 0 "Blad chkdsk (kod wyjscia: $($proc.ExitCode))."
        & $log "chkdsk $mountPoint zakonczony z kodem bledu: $($proc.ExitCode)." "ERROR"
        return $false
    }
}

function New-DiskPartitionWithOffset {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$DiskNumber,

        [double]$SkipStartGB = 0,

        [double]$SkipEndGB = 0,

        [string]$FileSystem = "NTFS",

        [string]$Label = "Isolated",

        [scriptblock]$LogCallback = $null
    )

    $log = {
        param($msg, $type)
        if ($LogCallback) { & $LogCallback $msg $type } else { Write-Host "[$type] $msg" }
    }

    if (-not (Test-IsAdmin)) {
        & $log "Blad SecOps: Partycjonowanie z przesunieciem wymaga uprawnien Administratora." "ERROR"
        return $null
    }

    $sysDiskIndices = Get-SystemDiskIndices
    if ($sysDiskIndices.Contains($DiskNumber)) {
        & $log "BLOKADA SECOPS: Dysk $DiskNumber jest dyskiem systemowym Windows! Operacja zablokowana." "ERROR"
        return $null
    }

    if ($SkipStartGB -lt 0 -or $SkipEndGB -lt 0) {
        & $log "Wartosci pomijania poczatku i konca musza byc nieujemne." "ERROR"
        return $null
    }

    $diskObj = Get-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
    if (-not $diskObj -or $diskObj.Size -le 0) {
        & $log "Nie znaleziono dysku fizycznego $DiskNumber lub brak nosnika." "ERROR"
        return $null
    }

    $totalBytes = [uint64]$diskObj.Size
    $totalGB = [Math]::Round($totalBytes / 1GB, 2)
    $gptReserveBytes = [uint64]2MB
    $startSkipBytes = if ($SkipStartGB -gt 0) {
        [uint64]([Math]::Floor(($SkipStartGB * 1GB) / 1MB) * 1MB)
    } else {
        $gptReserveBytes
    }
    if ($startSkipBytes -lt $gptReserveBytes) { $startSkipBytes = $gptReserveBytes }

    $endSkipBytes = if ($SkipEndGB -gt 0) {
        [uint64]([Math]::Floor(($SkipEndGB * 1GB) / 1MB) * 1MB)
    } else {
        [uint64]0
    }
    $endMarginBytes = [uint64]4MB

    if (($startSkipBytes + $endSkipBytes + $endMarginBytes + 1GB) -ge $totalBytes) {
        & $log "Zbyt duze pominiete obszary ($SkipStartGB GB + $SkipEndGB GB) dla dysku o rozmiarze $totalGB GB." "ERROR"
        return $null
    }

    $partSizeBytes = [uint64]([Math]::Floor(($totalBytes - $startSkipBytes - $endSkipBytes - $endMarginBytes) / 1MB) * 1MB)
    $partSizeGB = [Math]::Round($partSizeBytes / 1GB, 2)

    & $log "Czyszczenie Dysku $DiskNumber i inicjalizacja GPT z przesunieciem (Poczatek: +$SkipStartGB GB, Koniec: -$SkipEndGB GB, Nowy rozmiar: $partSizeGB GB)..." "INFO"
    $cleared = Clear-StorageDisk -DiskNumber $DiskNumber -RemoveData -LogCallback $LogCallback
    if (-not $cleared) { return $null }

    Start-Sleep -Milliseconds 800
    try {
        Initialize-Disk -Number $DiskNumber -PartitionStyle GPT -ErrorAction Stop | Out-Null
    } catch {
        & $log "Inicjalizacja GPT zwrocila: $($_.Exception.Message)" "WARN"
    }
    Start-Sleep -Milliseconds 600

    $usedLetters = [System.IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name.Substring(0, 1).ToUpper() }
    $freeLetter = (69..90 | ForEach-Object { [string][char]$_ } | Where-Object { $_ -notin $usedLetters }) | Select-Object -First 1
    if (-not $freeLetter) {
        & $log "Brak wolnych liter dysku w systemie." "ERROR"
        return $null
    }

    try {
        $part = New-Partition -DiskNumber $DiskNumber -Offset $startSkipBytes -Size $partSizeBytes -DriveLetter ([char]$freeLetter) -ErrorAction Stop
        Start-Sleep -Milliseconds 800
        try { Update-HostStorageCache -ErrorAction SilentlyContinue } catch {}
        $null = Format-Volume -DriveLetter ([char]$freeLetter) -FileSystem $FileSystem -NewFileSystemLabel $Label -Force -Confirm:$false -ErrorAction Stop
        & $log "Utworzono izolowana partycje $freeLetter`: ($partSizeGB GB, $FileSystem) z ominieciem stref brzegowych." "OK"
        return [string]"$freeLetter`:"
    } catch {
        & $log "Blad tworzenia partycji z przesunieciem: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

Export-ModuleMember -Function Test-IsAdmin, `
                              Ensure-FFmpeg, `
                              Ensure-YtDlp, `
                              Ensure-Nmap, `
                              Resolve-OptimalEncoder, `
                              Convert-MediaToMkv, `
                              Convert-MediaToGif, `
                              Start-DesktopScreenRecording, `
                              Stop-DesktopScreenRecording, `
                              Install-WinGetApps, `
                              Get-StorageDriveInventory, `
                              Get-StorageDriveHierarchy, `
                              Get-DiskHealthReport, `
                              Start-BitLockerCryptoShred, `
                              Mount-OrInitializeDisk, `
                              Clear-StorageDisk, `
                              Test-DiskSurfaceRead, `
                              Start-DiskZeroFill, `
                              Repair-StorageVolumeSectors, `
                              New-DiskPartitionWithOffset
