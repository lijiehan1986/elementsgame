$ErrorActionPreference = "Stop"

$projectPath = Split-Path -Parent $PSCommandPath
$documentsPath = Join-Path $env:USERPROFILE "Documents"
$godotPath = $null

$runningGodot = Get-CimInstance Win32_Process |
    Where-Object { $_.Name -eq "Godot_v4.7-stable_win64.exe" -and $_.ExecutablePath } |
    Select-Object -First 1

if ($runningGodot) {
    $godotPath = $runningGodot.ExecutablePath
}

if (-not $godotPath) {
    $godotExe = Get-ChildItem -LiteralPath $documentsPath -Filter "Godot_v4.7-stable_win64.exe" -Recurse -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($godotExe) {
        $godotPath = $godotExe.FullName
    }
}

if (-not $godotPath -or -not (Test-Path -LiteralPath $godotPath)) {
    Write-Host "Could not find Godot_v4.7-stable_win64.exe under Documents."
    Write-Host "Please open Godot once or put the Godot folder under Documents."
    Read-Host "Press Enter to close"
    exit 1
}

Start-Process -FilePath $godotPath -ArgumentList @("--path", $projectPath)
