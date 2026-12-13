# Why Study

**One tool, one video.** Every science tool from the *Why Study* YouTube channel, installable with **one command**.

Website: https://thekcverse.github.io/why-study/

## Install a tool in one command

Replace `wgcna` with any tool from the list below.

**Windows** (open PowerShell, paste, press Enter):
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/thekcverse/why-study/main/install.ps1))) wgcna
```

**Mac / Linux** (open Terminal, paste, press Enter):
```bash
curl -fsSL https://raw.githubusercontent.com/thekcverse/why-study/main/install.sh | bash -s wgcna
```

**Already have R?** Paste into the R or RStudio console:
```r
source("https://raw.githubusercontent.com/thekcverse/why-study/main/tools/wgcna/install.R")
```

The installer sets up R if it's missing, then the tool and everything it needs. The first run can take 5–20 minutes.

## Tools

| Episode | Tool | What it does | Page |
|---|---|---|---|
| 1 | `wgcna` | Finds teams of genes that work together and links them to traits | [Guide](https://thekcverse.github.io/why-study/#wgcna) |

## Add a new episode

1. Make `tools/<tool>/install.R`.
2. Add an entry to `TOOLS` in `docs/index.html`.
3. Add a row to the table above.

## What's inside

- `install.sh`: Mac and Linux installer. It installs R with Homebrew, the CRAN installer, or your Linux package manager.
- `install.ps1`: Windows installer. It installs R with winget or the CRAN installer.
- `tools/<tool>/install.R`: installs that tool's R packages.
- `docs/`: the website, served by GitHub Pages.

All scripts are plain text. Read them before you run them.
