# VODKA (skuza-oss/vodka) para GTA VI de Xbox Series, en un clic.
# Primera vez: descarga VODKA y sus runtimes de sus fuentes oficiales (verificando las huellas SHA-256),
# pide la carpeta del juego, aplica el perfil de NVIDIA a vodka.exe, deja los ajustes listos,
# precompila los shaders y abre el juego. Las siguientes veces solo abre el juego.
#
# Ajustes: Xbox Series S (o Series X con -SeriesX, para graficas de 12 GB o mas), salida 2560x1440, tope 60 fps, DLSS calidad con preset M,
# generacion de frames 2x, texturas ultra, todos los DLC del juego activados.
param(
    [switch]$SeriesX,      # arrancar como Xbox Series X en vez de Series S
    [switch]$NoPlay,       # prepararlo todo sin abrir el juego
    [switch]$SkipShaders,  # no precompilar (el juego los compila al jugar)
    [switch]$ChangeGame    # volver a elegir la carpeta del juego
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Version = 'v0.7.0'
$ZipUrl = "https://github.com/skuza-oss/vodka/releases/download/$Version/vodka-win64.zip"
$ZipSha256 = '5b13c9a6b0df6579185e0d856c015afacced2a65d93d4817838ba18f98880a19'
$Runtimes = @('D3D12', 'DLSS', 'Streamline', 'MFG', 'FSR', 'SDL3')
# Ultimate Edition y Vice City Pack (los add-ons que tiene en su consola).
$Owned = '9PN4LLBR8RCH,9PLVSSH8849X'

$root = Split-Path $PSScriptRoot -Parent
$app = Join-Path $root 'VODKA'
$state = Join-Path $app 'amigo'
$exe = Join-Path $app 'vodka.exe'
$logs = Join-Path $app 'logs'

if ($SeriesX) { $Console = 'series-x'; $ConsoleName = 'Series X' } else { $Console = 'series-s'; $ConsoleName = 'Series S' }

function Write-Step([string]$text) { Write-Host ''; Write-Host "==> $text" -ForegroundColor Cyan }
function Write-Note([string]$text) { Write-Host "    $text" -ForegroundColor DarkGray }
function Read-State([string]$name) {
    $f = Join-Path $state $name
    if (Test-Path -LiteralPath $f) { (Get-Content -LiteralPath $f -Raw).Trim() } else { $null }
}
function Write-State([string]$name, [string]$value) {
    [IO.File]::WriteAllText((Join-Path $state $name), $value)
}

$host.UI.RawUI.WindowTitle = "VODKA $Version - GTA VI (Xbox $ConsoleName)"
Write-Host "VODKA $Version para GTA VI - Xbox $ConsoleName, 1440p, DLSS calidad (preset M), FG 2x" -ForegroundColor Green
New-Item -ItemType Directory -Force $app, $state, $logs | Out-Null
Get-ChildItem -LiteralPath $root -Recurse -File -Include *.ps1, *.cmd -ErrorAction SilentlyContinue |
    Unblock-File -ErrorAction SilentlyContinue

# 1. Tarjeta grafica.
$gpu = Get-CimInstance Win32_VideoController | Where-Object Name -match 'NVIDIA' | Select-Object -First 1
if (-not $gpu) {
    Write-Host 'No veo una grafica NVIDIA: este launcher esta pensado para NVIDIA (DLSS).' -ForegroundColor Yellow
} else {
    Write-Note "Grafica: $($gpu.Name)"
}
# Series X reserva bastante mas memoria de video que Series S: con menos de 12 GB, aviso.
if ($SeriesX) {
    $vram = $null
    $smi = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
    if ($smi) {
        $out = & $smi.Source --query-gpu=memory.total --format=csv,noheader,nounits 2>$null | Select-Object -First 1
        if ("$out".Trim() -match '^\d+$') { $vram = [int]"$out".Trim() }
    }
    if ($vram) { Write-Note "Memoria de video: $vram MB" }
    if ($vram -and $vram -lt 12000) {
        Write-Host '    Aviso: Series X pide 12 GB de VRAM o mas; con esta grafica es mejor "Jugar VODKA.cmd" (Series S).' -ForegroundColor Yellow
    }
}

# 2. VODKA.
if ((Read-State 'version') -ne $Version -or -not (Test-Path -LiteralPath $exe)) {
    Write-Step "Descargando VODKA $Version (github.com/skuza-oss/vodka)"
    $zip = Join-Path $env:TEMP "vodka-$Version-win64.zip"
    & curl.exe -L --fail --retry 3 -o $zip $ZipUrl
    if ($LASTEXITCODE -ne 0) { throw "No se pudo descargar VODKA ($ZipUrl)." }
    $sha = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($sha -ne $ZipSha256) { Remove-Item -LiteralPath $zip; throw "La descarga de VODKA no coincide con la oficial (SHA-256 $sha)." }
    Write-Note 'Huella SHA-256 correcta.'
    Expand-Archive -LiteralPath $zip -DestinationPath $app -Force
    Remove-Item -LiteralPath $zip
    Write-State 'version' $Version
    Remove-Item -LiteralPath (Join-Path $state 'shaders') -ErrorAction SilentlyContinue
}

# 3. Runtimes (DirectX 12 Agility, DLSS, Streamline, MFG Unlocker, FSR, SDL3): el script de VODKA los
#    descarga de sus fuentes oficiales y comprueba cada huella; si ya estan, solo los verifica.
Write-Step 'Comprobando DLSS, Streamline, FSR y demas'
& (Join-Path $app 'scripts\get-runtimes.ps1') -Destination $app -Components $Runtimes
if (-not $?) { throw 'No se pudieron preparar los runtimes.' }

# 4. Carpeta del juego.
$game = Read-State 'game-dir'
if ($ChangeGame -or -not $game -or -not (Test-Path -LiteralPath (Join-Path $game 'game_scarlett_master.exe'))) {
    Write-Step 'Elige la carpeta del juego (la que tiene game_scarlett_master.exe)'
    Add-Type -AssemblyName System.Windows.Forms
    while ($true) {
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Carpeta de GTA VI (Xbox Series), la que contiene game_scarlett_master.exe'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { throw 'No se eligio la carpeta del juego.' }
        $game = $dlg.SelectedPath
        if (Test-Path -LiteralPath (Join-Path $game 'game_scarlett_master.exe')) { break }
        [System.Windows.Forms.MessageBox]::Show("En '$game' no esta game_scarlett_master.exe. Elige la carpeta del juego.", 'VODKA') | Out-Null
    }
    Write-State 'game-dir' $game
}
Write-Note "Juego: $game"
$title = Join-Path $game 'game_scarlett_master.exe'

# 5. Ajustes del juego (F10) y controles de teclado y raton: solo si aun no existen, para no pisar
#    lo que cambie desde el juego.
$settings = Join-Path $app 'data\7952987A\settings.ini'
if (-not (Test-Path -LiteralPath $settings)) {
    New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'settings.ini') $settings
    Write-Note 'Ajustes iniciales: DLSS calidad, FG 2x, texturas ultra.'
}
$bindings = Join-Path $app 'bindings.ini'
if (-not (Test-Path -LiteralPath $bindings)) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bindings.ini') $bindings }

# 6. Perfil de NVIDIA solo para vodka.exe (memoria de shaders del driver); pide permiso de
#    administrador una vez. No toca nada del sistema ni de otros juegos.
if ((Read-State 'nvprofile') -ne $exe -and $gpu) {
    Write-Step 'Perfil de NVIDIA para vodka.exe (Windows pedira permiso de administrador)'
    try {
        $p = Start-Process -FilePath $exe -ArgumentList 'nvprofile' -WorkingDirectory $app -Verb RunAs -Wait -PassThru
        if ($p.ExitCode -eq 0) { Write-State 'nvprofile' $exe; Write-Note 'Perfil aplicado.' }
        else { Write-Host "    El perfil no se aplico (codigo $($p.ExitCode)); se reintentara la proxima vez." -ForegroundColor Yellow }
    } catch {
        Write-Host '    Permiso denegado: se reintentara la proxima vez. El juego funciona igual.' -ForegroundColor Yellow
    }
}
# Acceso directo en el Escritorio para la consola con la que se abre.
$lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) "VODKA GTA VI ($ConsoleName).lnk"
$cmd = if ($SeriesX) { 'Jugar VODKA Series X.cmd' } else { 'Jugar VODKA.cmd' }
if (-not (Test-Path -LiteralPath $lnk)) {
    $sh = New-Object -ComObject WScript.Shell
    $s = $sh.CreateShortcut($lnk)
    $s.TargetPath = Join-Path $root $cmd
    $s.WorkingDirectory = $root
    $s.IconLocation = "$exe,0"
    $s.Save()
    Write-Note 'Acceso directo creado en el Escritorio.'
}

# 7. Entorno de VODKA: todo dentro de la carpeta VODKA (partidas, cache, logs).
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_DATA_DIR = Join-Path $app 'data'
$env:LARP_CACHE_DIR = Join-Path $app 'cache'
$env:LARP_DLSS_PATH = Join-Path $app 'dlss'
$env:LARP_STREAMLINE_DIR = Join-Path $app 'streamline'
$env:LARP_MFG_UNLOCKER = Join-Path $app 'mfg\MFGUnlocker.dll'
$env:LARP_FSR_PATH = Join-Path $app 'fsr'
$env:LARP_RESOLUTION = '2560x1440'
$env:LARP_FRAME_RATE = '60'
$env:LARP_DLSS_PRESET = 'M'
$env:LARP_OWNED = $Owned
$env:LARP_MNK_BINDINGS = $bindings
New-Item -ItemType Directory -Force $env:LARP_DATA_DIR, $env:LARP_CACHE_DIR | Out-Null
Set-Location -LiteralPath $app

# 8. Shaders: la primera vez (y tras cambiar de version) se precompilan todos, unos 30-40 minutos,
#    para que el juego no vaya a tirones. Si se corta, la proxima vez sigue donde lo dejo. Son los
#    mismos para Series S y Series X (una sola cache): cambiar de consola no repite este paso.
if (-not $SkipShaders -and (Read-State 'shaders') -ne $Version) {
    Write-Step 'Precompilando shaders (solo la primera vez, unos 30-40 minutos; no cierres esta ventana)'
    $p = Start-Process -FilePath $exe -ArgumentList @('prepare-shaders', "`"$game`"", '--pipelines') -NoNewWindow -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "La precompilacion fallo (codigo $($p.ExitCode)). Vuelve a abrir el launcher para seguir." }
    Write-State 'shaders' $Version
    Write-Note 'Shaders listos.'
}

if ($NoPlay) { Write-Step 'Todo listo.'; return }

# 9. Jugar.
Write-Step "Abriendo GTA VI como Xbox $ConsoleName (F10: ajustes; F9: rendimiento). No cierres esta ventana mientras juegas."
$log = Join-Path $logs 'play.log'
$args_ = @('run', "`"$title`"", '--execute', '--console', $Console, '--', '-skipToIIS')
$p = Start-Process -FilePath $exe -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
Get-Content -LiteralPath "$log.err" | Add-Content -LiteralPath $log
Remove-Item -LiteralPath "$log.err"
if ($p.ExitCode -ne 0) { throw "El juego se cerro con codigo $($p.ExitCode). Log: $log" }
