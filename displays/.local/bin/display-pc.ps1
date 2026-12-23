#Requires -Modules DisplayConfig
# Takes the PG27UCDM back from the Mac: restores the PC layout that display-save-pc.ps1 saved
# (PG27UCDM primary at 240 Hz, DELL to its right, Wacom under the DELL), then switches the
# PG27UCDM's input back to DisplayPort over DDC/CI. The layout comes first because Windows can only
# reach the monitor once it is enabled again.
# The layout holds this machine's adapter ids, so it lives in ~/.local/state rather than in the
# repo. The module must be imported before Import-Clixml, or the saved object will not convert back.
Import-Module DisplayConfig
. (Join-Path $HOME '.local/share/displays/ddc.ps1')

$layout = Join-Path $HOME '.local/state/displays/pc.xml'
if (-not (Test-Path $layout)) { throw "No saved PC layout at $layout; run display-save-pc.ps1 first." }
Import-Clixml $layout | Use-DisplayConfig -UpdateAdapterIds

# The re-enabled monitor can take a moment to show up as active.
$pg = $null
foreach ($attempt in 1..10) {
    $pg = Get-DisplayInfo | Where-Object { $_.DisplayName -eq 'PG27UCDM' -and $_.Active }
    if ($pg) { break }
    Start-Sleep -Milliseconds 500
}
if (-not $pg -or -not (Set-MonitorInput $pg.GdiDeviceName $PcInput)) {
    Write-Warning "PG27UCDM did not accept the input switch over DDC/CI; switch it with the monitor's button."
}
