#requires -Version 5.1
<#
.SYNOPSIS
Compare a local installer to an independently obtained digest. Do not launch it.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Installer,
      [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{64}$')][string]$Expected)
$ErrorActionPreference='Stop'
if (!(Test-Path -LiteralPath $Installer -PathType Leaf)) { throw 'File not found.' }
$hash=(Get-FileHash -LiteralPath $Installer -Algorithm SHA256).Hash
if ($hash -ne $Expected) { throw 'Installer checksum mismatch.' }
[pscustomobject]@{SHA256=$hash;DigestMatches=$true;Execution='None'}
