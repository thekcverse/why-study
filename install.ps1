# Why Study - one-command installer for Windows (PowerShell).
# Usage:  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/thekcverse/why-study/main/install.ps1))) wgcna
param([string]$Tool = "")
$ErrorActionPreference = "Stop"
$Base = "https://raw.githubusercontent.com/thekcverse/why-study/main"
function Say($m){ Write-Host "`n==> $m" -ForegroundColor Yellow }
function Die($m){ Write-Host "`nError: $m" -ForegroundColor Red; exit 1 }

if (-not $Tool) { Die "say which tool to install, e.g. ... ))) wgcna" }
if ($Tool -notmatch '^[a-z0-9-]+$') { Die "unknown tool name: $Tool" }
$RFile = Join-Path $env:TEMP "whystudy-$Tool.R"
try { Invoke-WebRequest "$Base/tools/$Tool/install.R" -OutFile $RFile -UseBasicParsing } catch { Die "no installer for '$Tool' yet" }

function Find-Rscript {
  $c = Get-Command Rscript.exe -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  $dirs = @("$env:ProgramFiles\R", "$env:LOCALAPPDATA\Programs\R") | Where-Object { Test-Path $_ }
  foreach ($d in $dirs) {
    $r = Get-ChildItem $d -Directory | Sort-Object Name -Descending | ForEach-Object { Join-Path $_.FullName "bin\Rscript.exe" } | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($r) { return $r }
  }
  return $null
}

$Rscript = Find-Rscript
if ($Rscript) { Say "R is already installed: $Rscript" }
else {
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    Say "Installing R with winget"
    winget install --id RProject.R -e --accept-package-agreements --accept-source-agreements
  } else {
    Say "Downloading R from CRAN"
    $page = Invoke-WebRequest "https://cloud.r-project.org/bin/windows/base/" -UseBasicParsing
    $exe = ($page.Links.href | Where-Object { $_ -match '^R-[0-9.]+-win\.exe$' } | Select-Object -First 1)
    if (-not $exe) { Die "could not find the R installer; get it from https://cran.r-project.org" }
    $setup = Join-Path $env:TEMP $exe
    Invoke-WebRequest "https://cloud.r-project.org/bin/windows/base/$exe" -OutFile $setup -UseBasicParsing
    Say "Installing R"
    Start-Process $setup -ArgumentList "/VERYSILENT","/NORESTART","/CURRENTUSER" -Wait
  }
  # Rtools is not needed: CRAN and Bioconductor ship Windows binaries.
  $Rscript = Find-Rscript
  if (-not $Rscript) { Die "R installed, but Rscript was not found. Close PowerShell, open it again and rerun the command." }
}

Say "Installing $Tool (this can take 5-20 minutes the first time)"
& $Rscript $RFile
