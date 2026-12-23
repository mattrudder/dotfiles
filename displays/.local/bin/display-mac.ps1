#Requires -Modules DisplayConfig
# Hands the PG27UCDM to the Mac: switches its input to USB-C over DDC/CI, makes the DELL primary,
# then disables the PG27UCDM. Primary moves before the disable because Windows will not disable
# the current primary.
param([switch]$DryRun)
Import-Module DisplayConfig
. (Join-Path $HOME '.local/share/displays/ddc.ps1')

$displays = Get-DisplayInfo
$pg = $displays | Where-Object DisplayName -eq 'PG27UCDM'
$dell = $displays | Where-Object DisplayName -eq 'DELL U2715H'
if (-not $pg -or -not $dell) { throw "Expected PG27UCDM and DELL U2715H; found: $($displays.DisplayName -join ', ')" }

if ($DryRun) {
    "would set $($pg.GdiDeviceName) (PG27UCDM) input to 0x{0:X2}, set primary $($dell.DisplayId) (DELL), then disable $($pg.DisplayId) (PG27UCDM)" -f $MacInput
    return
}

# A failed switch still leaves the Windows half worth doing; the monitor's own input button
# finishes the job.
if (-not (Set-MonitorInput $pg.GdiDeviceName $MacInput)) {
    Write-Warning "PG27UCDM did not accept the input switch over DDC/CI; switch it with the monitor's button."
}
Set-DisplayPrimary -DisplayId $dell.DisplayId
Disable-Display -DisplayId $pg.DisplayId
