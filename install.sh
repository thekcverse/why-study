#!/usr/bin/env bash
# Why Study — one-command installer for macOS and Linux.
# Usage: curl -fsSL https://raw.githubusercontent.com/thekcverse/why-study/main/install.sh | bash -s <tool>
set -euo pipefail
TOOL="${1:-}"
BASE="https://raw.githubusercontent.com/thekcverse/why-study/main"
say(){ printf '\n\033[1;33m==> %s\033[0m\n' "$*"; }
die(){ printf '\n\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }

[ -n "$TOOL" ] || die "say which tool to install, e.g.  bash -s wgcna"
case "$TOOL" in *[!a-z0-9-]*) die "unknown tool name: $TOOL";; esac
curl -fsSL "$BASE/tools/$TOOL/install.R" -o /dev/null || die "no installer for '$TOOL' yet"

SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null && SUDO="sudo"

install_r_mac(){
  if command -v brew >/dev/null; then say "Installing R with Homebrew"; brew install --cask r; return; fi
  case "$(uname -m)" in arm64) DIR="big-sur-arm64"; SUF="arm64";; *) DIR="big-sur-x86_64"; SUF="x86_64";; esac
  URL="https://cloud.r-project.org/bin/macosx/$DIR/base/"
  PKG=$(curl -fsSL "$URL" | grep -o "R-[0-9.]*-$SUF.pkg" | sort -uV | tail -1)
  [ -n "$PKG" ] || die "could not find the R installer; get it from https://cran.r-project.org"
  say "Downloading $PKG from CRAN"
  curl -fL "$URL$PKG" -o "/tmp/$PKG"
  say "Installing R (your Mac password may be asked)"
  sudo installer -pkg "/tmp/$PKG" -target /
  export PATH="/usr/local/bin:/Library/Frameworks/R.framework/Resources/bin:$PATH"
}

install_r_linux(){
  say "Installing R (your password may be asked)"
  if command -v apt-get >/dev/null; then
    $SUDO apt-get update -y && $SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y r-base r-base-dev build-essential gfortran libcurl4-openssl-dev libssl-dev libxml2-dev libuv1-dev libfontconfig1-dev libfreetype6-dev libharfbuzz-dev libfribidi-dev libpng-dev libjpeg-dev libtiff-dev libicu-dev zlib1g-dev
  elif command -v dnf >/dev/null; then $SUDO dnf install -y R libcurl-devel openssl-devel libxml2-devel libuv-devel fontconfig-devel freetype-devel harfbuzz-devel fribidi-devel libpng-devel libjpeg-turbo-devel libtiff-devel
  elif command -v yum >/dev/null; then $SUDO yum install -y epel-release && $SUDO yum install -y R
  elif command -v pacman >/dev/null; then $SUDO pacman -Sy --noconfirm r gcc-fortran
  elif command -v zypper >/dev/null; then $SUDO zypper install -y R-base R-base-devel
  else die "unknown Linux; install R from https://cran.r-project.org and run this again"; fi
}

if command -v Rscript >/dev/null; then
  say "R is already installed: $(Rscript --version 2>&1 | head -1)"
else
  case "$(uname -s)" in
    Darwin) install_r_mac;;
    Linux)  install_r_linux;;
    *) die "on Windows use the PowerShell command from the README";;
  esac
  command -v Rscript >/dev/null || die "R installed, but Rscript not found. Open a new terminal and run this again."
fi

say "Installing $TOOL (this can take 5-20 minutes the first time)"
curl -fsSL "$BASE/tools/$TOOL/install.R" -o "/tmp/whystudy-$TOOL.R"
Rscript "/tmp/whystudy-$TOOL.R"
