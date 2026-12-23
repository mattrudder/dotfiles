#Requires -Modules DisplayConfig
# Saves the current arrangement as the layout display-pc.ps1 restores. Run it while the screens
# are set up the PC way.
Import-Module DisplayConfig

$dir = Join-Path $HOME '.local/state/displays'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
Get-DisplayConfig | Export-Clixml (Join-Path $dir 'pc.xml')
