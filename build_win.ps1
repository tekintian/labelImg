#!/usr/bin/env pwsh
<#
.SYNOPSIS
    PowerShell script to build labelImg for Windows
.DESCRIPTION
    This script builds labelImg application for Windows using PyInstaller.
    It handles dependency installation, resource compilation, and packaging.
.PARAMETER PythonPath
    Path to Python executable (optional, uses system Python by default)
.PARAMETER UseVenv
    Use existing virtual environment in ./venv (default: true)
.PARAMETER Clean
    Clean previous build artifacts before building
.PARAMETER InstallDeps
    Install/upgrade dependencies (default: false)
.EXAMPLE
    .\build.ps1
    Build with default settings (assumes dependencies are already installed)
.EXAMPLE
    .\build.ps1 -Clean
    Clean and rebuild
.EXAMPLE
    .\build.ps1 -InstallDeps
    Build and install dependencies
#>

param(
    [string]$PythonPath = "python",
    [switch]$UseVenv = $true,
    [switch]$Clean,
    [switch]$InstallDeps
)

# Error handling
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  labelImg Windows Build Script" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Function to check if command exists
function Test-Command {
    param([string]$Command)
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

# Determine Python executable
if ($UseVenv -and (Test-Path "$ScriptDir\venv\Scripts\python.exe")) {
    $PythonPath = "$ScriptDir\venv\Scripts\python.exe"
    $PipPath = "$ScriptDir\venv\Scripts\pip.exe"
    Write-Host "Using virtual environment Python: $PythonPath`n" -ForegroundColor Green
}

# Check if Python is available
Write-Host "Checking Python installation..." -ForegroundColor Yellow
try {
    & $PythonPath --version
    Write-Host "Python found successfully!`n"
} catch {
    Write-Error "Python not found at '$PythonPath'. Please install Python 3.7+ or specify correct path."
    exit 1
}

# Set working directory to script directory
Set-Location $ScriptDir

# Clean previous build if requested
if ($Clean) {
    Write-Host "Cleaning previous build artifacts..." -ForegroundColor Yellow
    @("build", "dist", "__pycache__", "*.spec", "resources.py") | ForEach-Object {
        if (Test-Path $_) {
            Remove-Item -Recurse -Force $_ -ErrorAction SilentlyContinue
            Write-Host "  Removed: $_"
        }
    }
    
    # Clean python cache recursively
    Get-ChildItem -Recurse -Filter "__pycache__" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Recurse -Filter "*.pyc" | Remove-Item -Force -ErrorAction SilentlyContinue
    Write-Host "Clean complete.`n"
}

# Create virtual environment if not exists and UseVenv is true
if ($UseVenv -and -not (Test-Path "venv")) {
    Write-Host "Creating virtual environment..." -ForegroundColor Yellow
    & $PythonPath -m venv venv
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to create virtual environment"
        exit 1
    }
    Write-Host "Virtual environment created.`n"
    
    # Update Python path to use venv
    $PythonPath = "$ScriptDir\venv\Scripts\python.exe"
    $PipPath = "$ScriptDir\venv\Scripts\pip.exe"
}

# Activate virtual environment logic
if ($UseVenv) {
    Write-Host "Using virtual environment..." -ForegroundColor Yellow
    $env:VIRTUAL_ENV = "$ScriptDir\venv"
    $env:PATH = "$ScriptDir\venv\Scripts;$env:PATH"
    Write-Host "Virtual environment activated.`n"
}

# Upgrade pip
if (-not $NoDeps) {
    Write-Host "Upgrading pip..." -ForegroundColor Yellow
    & $PythonPath -m pip install --upgrade pip
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed to upgrade pip (this may not be critical)"
    }
    Write-Host "Pip ready.`n"
}

# Install dependencies if requested
if (-not $NoDeps) {
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    
    # Use requirements.txt with UTF-8 encoding (or install directly)
    $env:PYTHONIOENCODING = "utf-8"
    
    # Try installing from requirements.txt
    $depInstallSuccess = $false
    if (Test-Path "requirements.txt") {
        Write-Host "Installing from requirements.txt..." -ForegroundColor Cyan
        & $PythonPath -m pip install -r requirements.txt
        if ($LASTEXITCODE -eq 0) {
            $depInstallSuccess = $true
        }
    }
    
    # If requirements.txt fails, install directly
    if (-not $depInstallSuccess) {
        Write-Host "Installing dependencies directly..." -ForegroundColor Cyan
        & $PythonPath -m pip install PyQt5 lxml pyinstaller
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to install dependencies"
            exit 1
        }
    }
    Write-Host "Dependencies installed.`n"
}

# Check if pyrcc5 exists
Write-Host "Checking for pyrcc5..." -ForegroundColor Yellow
$pyrcc5Path = if ($UseVenv) {
    "$ScriptDir\venv\Scripts\pyrcc5.exe"
} else {
    "pyrcc5"
}

if (-not (Test-Path $pyrcc5Path)) {
    # Try to find it in Scripts
    if (Test-Command "pyrcc5") {
        $pyrcc5Path = "pyrcc5"
    } else {
        Write-Error "pyrcc5 not found. PyQt5 may not be properly installed."
        Write-Host "Try reinstalling PyQt5: pip install --force-reinstall PyQt5`n"
        exit 1
    }
}

# Generate resources file
Write-Host "Generating resources file..." -ForegroundColor Yellow
Write-Host "  Command: $pyrcc5Path -o resources.py resources.qrc" -ForegroundColor Gray
& $pyrcc5Path -o resources.py resources.qrc
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to generate resources.py"
    exit 1
}
Write-Host "Resources file generated successfully.`n"

# Verify resources.py was created
if (-not (Test-Path "resources.py")) {
    Write-Error "resources.py was not created. Build failed."
    exit 1
}

# Build with PyInstaller
Write-Host "Building application with PyInstaller..." -ForegroundColor Yellow
$pyinstallerArgs = @(
    "--name=labelImg",
    "--windowed",
    "--onefile",
    "--icon=resources/icons/app.ico",
    "--add-data=resources;resources",
    "--hidden-import=PyQt5.QtCore",
    "--hidden-import=PyQt5.QtGui",
    "--hidden-import=PyQt5.QtWidgets",
    "labelImg.py"
)

Write-Host "  PyInstaller arguments: $($pyinstallerArgs -join ' ')" -ForegroundColor Gray
& $PythonPath -m PyInstaller $pyinstallerArgs

if ($LASTEXITCODE -ne 0) {
    Write-Error "PyInstaller build failed"
    exit 1
}
Write-Host "PyInstaller build completed.`n"

# Check if executable was created
$exePath = "dist\labelImg.exe"
if (-not (Test-Path $exePath)) {
    Write-Error "Executable was not created at $exePath"
    exit 1
}

# Get file size
$fileSize = (Get-Item $exePath).Length
$fileSizeMB = [math]::Round($fileSize / 1MB, 2)

Write-Host "========================================" -ForegroundColor Green
Write-Host "  Build completed successfully!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green
Write-Host "Executable: $exePath" -ForegroundColor Cyan
Write-Host "Size: $fileSizeMB MB`n" -ForegroundColor Cyan
Write-Host "You can now run the application:" -ForegroundColor Yellow
Write-Host "  .\$exePath`n" -ForegroundColor White