<#
.SYNOPSIS
  Sets every komorebi workspace layout from its monitor's live orientation:
  portrait -> rows, landscape -> bsp.
.DESCRIPTION
  komorebi.json picks per-monitor config by index, not orientation, so the 2K gets the
  same workspaces whether it is a portrait side monitor or the single landscape main.
  komorebi.ahk runs this on WM_DISPLAYCHANGE and at startup.
.PARAMETER DryRun
  Print the komorebic commands instead of running them.
#>
param([switch]$DryRun)

try { $state = komorebic state | ConvertFrom-Json } catch { exit 0 }   # komorebi not running

$monitors = @($state.monitors.elements)
for ($m = 0; $m -lt $monitors.Count; $m++) {
  $size = $monitors[$m].size
  $want = if (($size.bottom - $size.top) -gt ($size.right - $size.left)) { 'Rows' } else { 'BSP' }
  $workspaces = @($monitors[$m].workspaces.elements)
  for ($w = 0; $w -lt $workspaces.Count; $w++) {
    $cur = $workspaces[$w].layout.Default
    if (-not $cur -or $cur -eq $want) { continue }   # no .Default = custom layout, leave it alone
    if ($DryRun) { "komorebic workspace-layout $m $w $($want.ToLower())"; continue }
    komorebic workspace-layout $m $w $want.ToLower() | Out-Null
  }
}
