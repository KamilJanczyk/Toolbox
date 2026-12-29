@{
    RootModule           = 'ToolboxEngine.psm1'
    ModuleVersion        = '0.2.12'
    GUID                 = 'e942f982-f58c-4a34-a3db-1c2512a9bc41'
    Author               = 'Toolbox Administrator'
    CompanyName          = 'Toolbox'
    Copyright            = '(c) 2026. All rights reserved.'
    Description          = 'Modul silnika automatyzacji, transkodowania multimediow, rejestracji pulpitu oraz zarzadzania pakietami dla projektu Toolbox.'
    PowerShellVersion    = '5.1'
    FunctionsToExport    = @(
        'Test-IsAdmin',
        'Ensure-FFmpeg',
        'Ensure-YtDlp',
        'Ensure-Nmap',
        'Resolve-OptimalEncoder',
        'Convert-MediaToMkv',
        'Convert-MediaToGif',
        'Start-DesktopScreenRecording',
        'Stop-DesktopScreenRecording',
        'Install-WinGetApps',
        'Update-WinGetApps',
        'Get-StorageDriveInventory',
        'Get-StorageDriveHierarchy',
        'Get-DiskHealthReport',
        'Start-BitLockerCryptoShred',
        'Mount-OrInitializeDisk',
        'Clear-StorageDisk',
        'Test-DiskSurfaceRead',
        'Start-DiskZeroFill',
        'Repair-StorageVolumeSectors',
        'New-DiskPartitionWithOffset'
    )
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
}
