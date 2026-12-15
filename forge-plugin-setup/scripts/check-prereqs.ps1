# Checks Forge development prerequisites on Windows.
# Reports status only. It does not install NVM for Windows; the user installs that.
# Usage: powershell -ExecutionPolicy Bypass -File check-prereqs.ps1

function Show-Ok($msg)   { Write-Host "[OK]      $msg" -ForegroundColor Green }
function Show-Miss($msg) { Write-Host "[MISSING] $msg" -ForegroundColor Yellow }

# NVM for Windows
if (Get-Command nvm -ErrorAction SilentlyContinue) {
    Show-Ok "NVM for Windows $(nvm version)"
} else {
    Show-Miss "NVM for Windows. Install from https://github.com/coreybutler/nvm-windows/releases, then open a new PowerShell window."
}

# Node 22
$node = $null
if (Get-Command node -ErrorAction SilentlyContinue) { $node = (node -v) }
if ($node -and $node.StartsWith("v22.")) {
    Show-Ok "Node $node"
} else {
    Show-Miss "Node 22 (found: $(if ($node) { $node } else { 'none' })). Run: nvm install 22 ; nvm use 22"
}

# npm
if (Get-Command npm -ErrorAction SilentlyContinue) {
    Show-Ok "npm $(npm -v)"
} else {
    Show-Miss "npm (installed with Node)"
}

# git
if (Get-Command git -ErrorAction SilentlyContinue) {
    Show-Ok (git --version)
} else {
    Show-Miss "git. Install Git for Windows from https://git-scm.com/download/win"
}

# Forge CLI
if (Get-Command forge -ErrorAction SilentlyContinue) {
    Show-Ok "Forge CLI $(forge --version 2>$null | Select-Object -First 1)"
    Write-Host "--- forge whoami ---"
    forge whoami 2>&1 | Select-Object -First 5
} else {
    Show-Miss "Forge CLI. Run: npm install -g @forge/cli (after approval)"
}
