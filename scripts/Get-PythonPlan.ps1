#requires -Version 5.1
# Historical target for a compatibility-limited workload. No package changes.
[CmdletBinding()]
param([string]$Path="$PSScriptRoot/../examples/runtimes.csv",
      [ValidatePattern('^3\.13\.\d+$')][string]$Target='3.13.18')
$ErrorActionPreference='Stop'
foreach ($item in (Import-Csv -LiteralPath $Path)) {
    $v=$null
    $decision=if ($item.Type -eq 'Launcher') {'Verify runtime'}
        elseif ($item.Type -eq 'Bundled') {'Vendor review'}
        elseif ($item.Type -ne 'Interpreter' -or $item.Version -notmatch '^\d+\.\d+\.\d+$' -or
                ![version]::TryParse($item.Version,[ref]$v)) {'Inspect'}
        elseif ($item.Scope -ne 'Machine') {'User context'}
        elseif ($item.Arch -ne 'x64') {'Architecture hold'}
        elseif ($v.Major -ne 3 -or $v.Minor -ne 13) {'Compatibility hold'}
        elseif ($v -lt [version]$Target) {'Pilot candidate'}
        else {'Meets target'}
    [pscustomobject]@{Asset=$item.Asset;Component=$item.Type;Version=$item.Version;Decision=$decision}
}
