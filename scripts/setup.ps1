$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$project = Split-Path -Parent $PSScriptRoot
$tools = Join-Path (Split-Path -Parent $project) 'PortableDev-tools'
if (-not [Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
    throw 'This setup requires Windows x64.'
}
New-Item -ItemType Directory -Force -Path $tools | Out-Null
$temp = Join-Path $tools ('.setup-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temp | Out-Null

function Get-CheckedFile([string]$Url, [string]$Destination, [string]$Sha256) {
    if ($Sha256 -notmatch '^[a-fA-F0-9]{64}$') {
        throw "Invalid SHA-256 for $Url"
    }
    Write-Host "Downloading $Url"
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $Destination
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $Destination).Hash
    if ($actual -ne $Sha256) {
        throw "SHA-256 mismatch for $Url"
    }
}

function Assert-Success([string]$Description) {
    if ($LASTEXITCODE -ne 0) {
        throw "$Description failed with exit code $LASTEXITCODE"
    }
}

function Assert-AvailableTarget([string]$Target, [string]$ExpectedFile) {
    if (Test-Path -LiteralPath $Target) {
        if (Test-Path -LiteralPath (Join-Path $Target $ExpectedFile) -PathType Leaf) {
            return $false
        }
        throw "Incomplete tool directory: $Target. Inspect it and remove or rename it before retrying."
    }
    return $true
}

try {
    $git = Join-Path $tools 'git'
    if (Assert-AvailableTarget $git 'cmd\git.exe') {
        $archive = Join-Path $temp 'git.exe'
        $extractor = Join-Path $temp '7zr.exe'
        $stage = Join-Path $temp 'git'
        Get-CheckedFile 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/PortableGit-2.56.1.2-64-bit.7z.exe' $archive '61c3b2828a05e801c8b0f70abfd6df3d8af8c25dfd117d96aadb28f6f326f391'
        Get-CheckedFile 'https://github.com/ip7z/7zip/releases/download/26.06/7zr.exe' $extractor 'e80db2dad715a6c5adabe292d31ed54e11f4e9b99ca349827b50573b175891bc'
        Write-Host 'Extracting Git...'
        & $extractor x -t7z $archive "-o`"$stage`"" -y | Out-Host
        Assert-Success 'Git extraction'
        $postInstall = Join-Path $stage 'post-install.bat'
        if (-not (Test-Path (Join-Path $stage 'cmd\git.exe') -PathType Leaf) -or
            -not (Test-Path $postInstall -PathType Leaf)) {
            throw "Git extraction did not create the expected files in $stage."
        }
        Write-Host 'Initializing PortableGit...'
        # The original script deletes itself; run a copy so cmd can finish reading it.
        $postInstallRunner = Join-Path $stage 'run-post-install.bat'
        Copy-Item -LiteralPath $postInstall -Destination $postInstallRunner
        & $postInstallRunner
        Assert-Success 'PortableGit initialization'
        if (Test-Path $postInstall) {
            throw 'PortableGit initialization did not finish.'
        }
        Remove-Item -LiteralPath $postInstallRunner
        & (Join-Path $stage 'cmd\git.exe') --version
        Assert-Success 'PortableGit check'
        Move-Item -LiteralPath $stage -Destination $git
    }

    $flutter = Join-Path $tools 'flutter'
    if (Assert-AvailableTarget $flutter 'bin\flutter.bat') {
        $archive = Join-Path $temp 'flutter.zip'
        Get-CheckedFile 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.1-stable.zip' $archive '33c1e3d4dd08f1136ddb9c7976cfd2b0ab20296f1565b78ba176a4cbb4e140eb'
        Write-Host 'Extracting Flutter...'
        & tar.exe -xf $archive -C $temp
        Assert-Success 'Flutter extraction'
        if (-not (Test-Path (Join-Path $temp 'flutter\bin\flutter.bat'))) {
            throw 'Flutter archive does not contain the expected SDK.'
        }
        Move-Item -LiteralPath (Join-Path $temp 'flutter') -Destination $flutter
    }

    $python = Join-Path $tools 'python'
    if (Assert-AvailableTarget $python 'python.exe') {
        $archive = Join-Path $temp 'python.tar.gz'
        Get-CheckedFile 'https://github.com/astral-sh/python-build-standalone/releases/download/20261210/cpython-3.13.18%2B20261210-x86_64-pc-windows-msvc-install_only.tar.gz' $archive '574ba73ee3938dca850fa6962721f4a4fb93b40c837c7fae8ea09e6a35598ee3'
        Write-Host 'Extracting Python...'
        & tar.exe -xzf $archive -C $temp
        Assert-Success 'Python extraction'
        if (-not (Test-Path (Join-Path $temp 'python\python.exe'))) {
            throw 'Python archive does not contain python.exe.'
        }
        Move-Item -LiteralPath (Join-Path $temp 'python') -Destination $python
    }

    $vscode = Join-Path $tools 'vscode'
    if (Assert-AvailableTarget $vscode 'Code.exe') {
        $release = Invoke-RestMethod -UseBasicParsing -Uri 'https://update.code.visualstudio.com/api/update/win32-x64-archive/stable/latest'
        if ($release.url -notmatch '^https://' -or -not $release.sha256hash) {
            throw 'Invalid VS Code release metadata.'
        }
        $archive = Join-Path $temp 'vscode.zip'
        $stage = Join-Path $temp 'vscode'
        Get-CheckedFile $release.url $archive $release.sha256hash
        Write-Host 'Extracting VS Code...'
        New-Item -ItemType Directory -Path $stage | Out-Null
        & tar.exe -xf $archive -C $stage
        Assert-Success 'VS Code extraction'
        if (-not (Test-Path (Join-Path $stage 'Code.exe'))) {
            throw 'VS Code archive does not contain Code.exe.'
        }
        New-Item -ItemType Directory -Path (Join-Path $stage 'data') | Out-Null
        Move-Item -LiteralPath $stage -Destination $vscode
    }
    if (-not (Test-Path (Join-Path $vscode 'data') -PathType Container)) {
        throw 'VS Code portable data directory is missing. Inspect the installation before retrying.'
    }

    $env:FLUTTER_ROOT = $flutter
    $env:PUB_CACHE = Join-Path $tools 'pub-cache'
    $env:PATH = "$git\cmd;$flutter\bin;$python;$python\Scripts;$env:PATH"
    foreach ($extension in @('Dart-Code.flutter', 'ms-python.python')) {
        Write-Host "Installing VS Code extension $extension..."
        & (Join-Path $vscode 'bin\code.cmd') --install-extension $extension
        Assert-Success "Installing $extension"
    }
    Write-Host 'Checking tools and resolving Flutter dependencies...'
    & (Join-Path $git 'cmd\git.exe') --version
    Assert-Success 'Git check'
    & (Join-Path $python 'python.exe') --version
    Assert-Success 'Python check'
    & (Join-Path $python 'python.exe') -m pip --version
    Assert-Success 'pip check'
    Push-Location $project
    try {
        & (Join-Path $flutter 'bin\flutter.bat') pub get
        Assert-Success 'flutter pub get'
    }
    finally {
        Pop-Location
    }
}
finally {
    if (Test-Path -LiteralPath $temp) {
        Remove-Item -LiteralPath $temp -Recurse -Force
    }
}
