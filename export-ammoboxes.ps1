<#
.SYNOPSIS
    Batch-exports printable parts and 3D preview assemblies for ammo_box.scad
    across a matrix of cartridges, arrangements, packing patterns, and latch options.

.DESCRIPTION
    PowerShell batch export engine with complete feature parity to export_ammoboxes.py.
    Supports native Windows OpenSCAD as well as Wine-bridged execution on Linux/macOS.

    Features:
    - Multi-combinational text configuration files (-Config) with block syntax.
    - Strict precedence hierarchy: CLI parameters > Config file settings > SCAD defaults.
    - Cartesian-product combinatorial iteration across cartridges, arrangements, and custom parameters.
    - Full configuration strings reflected in .zip archive and .png preview filenames.
    - Unified single-archive packaging for ideal ammo can fitment packs, preserving layer subfolders.
    - 1080p 3D assembly preview rendering (-Preview) placed outside archives in the parent directory.
    - Standalone .zip archive packaging (-Zip) per configuration.
    - Optional cleanup of uncompressed source folders (-DeleteAfterZip) after archive verification.
    - Smart skip detection checking both filesystem existence and .zip archive contents.
    - Throttled background process pooling with asynchronous pipe drainage to prevent deadlocks.

.PARAMETER ShellType
    One or more cartridge names, matching name[0] in cartridge_db.scad exactly.
    Aliases: -Cartridge, -cartridges, -shelltype, -shell-type.

.PARAMETER Arrangement
    One or more ROWSxCOLS strings, e.g. 10x10, 8x12. Accepts x, X or * as separator.
    Aliases: -Layout, -RowsByCols, -arrangement, -layouts.

.PARAMETER Preset
    One or more preset names from ammo_box.json to export.
    Aliases: -p, -presets.

.PARAMETER PresetFile
    Path to the JSON presets library file. Defaults to .\ammo_box.json.

.PARAMETER Pattern
    Packing pattern: hex, square, or both. Defaults to both.
    Alias: -patterns.

.PARAMETER Config
    Path to multi-combinational batch export configuration text file (e.g. export_config.txt).
    Aliases: -ConfigFile, -c.

.PARAMETER ScadFile
    Path to OpenSCAD script. Defaults to .\ammo_box.scad.

.PARAMETER OutputDir
    Root directory for exported meshes, archives, and logs. Defaults to .\stl.
    Aliases: -Output, -o.

.PARAMETER OpenScadPath
    Path to openscad executable (GUI .exe or console .com).

.PARAMETER Format
    Export mesh format (stl, binstl, asciistl, 3mf, off, amf). Defaults to binstl.

.PARAMETER Backend
    Rendering backend: auto, backend, enable, none. Defaults to auto (probes for Manifold).

.PARAMETER Jobs
    Number of concurrent export worker processes (1 to 64). Defaults to 4.
    Alias: -j.

.PARAMETER Define
    Hashtable of extra OpenSCAD variable overrides (-D var=val).
    Alias: -D.

.PARAMETER Only
    Array of specific part keys to export.
    Aliases: -output, -parts.

.PARAMETER AllParts
    Export all 17 distinct part types including diagnostic previews and standalone latches.

.PARAMETER Preview
    Render 1080p 3D assembly preview image (<config_stem>.png) placed outside the archive.

.PARAMETER CropPreview
    Automatically crop excess background whitespace around preview PNG renders (default: enabled).
    Alias: -croppreview.

.PARAMETER NoCropPreview
    Disable automatic cropping of preview PNG renders.

.PARAMETER CropPadding
    Padding in pixels around model when cropping preview PNG renders (default: 30).
    Aliases: -croppadding, -PreviewPadding.

.PARAMETER Zip
    Bundle each exported configuration into a standalone .zip archive.

.PARAMETER Strict
    Enable strict assertion checks in OpenSCAD (strict_checks = true).

.PARAMETER HardWarnings
    Pass --hardwarnings to OpenSCAD so built-in warnings abort the render.

.PARAMETER Force
    Overwrite files that already exist on disk instead of skipping them.
    Aliases: -Overwrite, -f.

.PARAMETER DeleteAfterZip
    In zip mode, delete uncompressed output folder and STL files after verifying archive integrity.
    Leaves only <config_stem>.zip and <config_stem>*.png preview files.
    Alias: -delete_after_zip.

.PARAMETER DryRun
    Print generated OpenSCAD command lines without running renders.

.EXAMPLE
    .\export-ammoboxes.ps1 -ShellType "9x19mm" -Arrangement 10x7 -Pattern hex

.EXAMPLE
    .\export-ammoboxes.ps1 -Config export_config.example.txt -ShellType "9x19mm"

.EXAMPLE
    .\export-ammoboxes.ps1 -Preset "9mm 30 cal ideal pack" -Config expconfig_latches.txt -Force -DeleteAfterZip
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [Alias('Cartridge', 'cartridges', 'shelltype', 'shell-type')]
    [string[]] $ShellType,

    [Parameter(Position = 1)]
    [Alias('Layout', 'RowsByCols', 'arrangement', 'layouts')]
    [string[]] $Arrangement,

    [Alias('p', 'presets')]
    [string[]] $Preset,

    [string] $PresetFile = '.\ammo_box.json',

    [Alias('patterns')]
    [string] $Pattern,

    [Alias('c', 'ConfigFile')]
    [string] $Config,

    [string] $ScadFile = '.\ammo_box.scad',

    [Alias('o', 'Output')]
    [string] $OutputDir = '.\stl',

    [string] $OpenScadPath = 'C:\Program Files\OpenSCAD (Nightly)\openscad.exe',

    [ValidateSet('stl', 'binstl', 'asciistl', '3mf', 'off', 'amf')]
    [string] $Format = 'binstl',

    [ValidateSet('auto', 'backend', 'enable', 'none')]
    [string] $Backend = 'auto',

    [Alias('j')]
    [ValidateRange(1, 64)]
    [int] $Jobs = 4,

    [Alias('D')]
    [hashtable] $Define = @{},

    [Alias('output', 'parts')]
    [string[]] $Only,

    [switch] $AllParts,

    [switch] $Preview,

    [Alias('croppreview')]
    [switch] $CropPreview,

    [switch] $NoCropPreview,

    [Alias('croppadding', 'PreviewPadding')]
    [int] $CropPadding = 30,

    [switch] $Zip,

    [switch] $Strict,

    [switch] $HardWarnings,

    [Alias('Overwrite', 'f')]
    [switch] $Force,

    [Alias('delete_after_zip')]
    [switch] $DeleteAfterZip,

    [Alias('RequireManifold')]
    [switch] $ManifoldOnly,

    [switch] $CleanManifest,

    [switch] $DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ============================================================
#  Helper Functions
# ============================================================

# Windows CommandLineToArgvW quoting. Wrap the token, escape embedded
# quotes as \", and double any backslash run that butts against a quote.
function ConvertTo-WinArg {
    param([string] $Token)
    if ($Token -notmatch '[\s"]') { return $Token }
    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.Append('"')
    $slashes = 0
    foreach ($ch in $Token.ToCharArray()) {
        if ($ch -eq '\') { $slashes++; continue }
        if ($ch -eq '"') {
            [void]$sb.Append('\' * ($slashes * 2 + 1)).Append('"')
        } else {
            [void]$sb.Append('\' * $slashes).Append($ch)
        }
        $slashes = 0
    }
    [void]$sb.Append('\' * ($slashes * 2)).Append('"')
    return $sb.ToString()
}

# Render a PowerShell value as an OpenSCAD literal string.
function ConvertTo-ScadLiteral {
    param($Value)
    if ($null -eq $Value)      { return 'undef' }
    if ($Value -is [bool])     { return $(if ($Value) { 'true' } else { 'false' }) }
    if ($Value -is [switch])   { return $(if ($Value.IsPresent) { 'true' } else { 'false' }) }
    if ($Value -is [array])    { return '[' + (($Value | ForEach-Object { ConvertTo-ScadLiteral $_ }) -join ',') + ']' }
    if ($Value -is [string])   {
        $str = [string]$Value.Trim()
        if ($str -eq 'true')   { return 'true' }
        if ($str -eq 'false')  { return 'false' }
        if ($str -eq 'undef')  { return 'undef' }
        if ($str -match '^-?(\d+(\.\d*)?|\.\d+)([eE][+-]?\d+)?$') {
            return $str
        }
        if ($str.StartsWith('[') -and $str.EndsWith(']')) {
            try {
                $arr = ConvertFrom-Json $str -ErrorAction Stop
                if ($arr -is [array]) {
                    return '[' + (($arr | ForEach-Object { ConvertTo-ScadLiteral $_ }) -join ',') + ']'
                }
            } catch {}
        }
        return '"' + ($str.Replace('\', '\\').Replace('"', '\"')) + '"'
    }
    return [string]([double]$Value).ToString([System.Globalization.CultureInfo]::InvariantCulture)
}

function Get-SafeName {
    param([string] $Text)
    $s = $Text -replace '[^\w\.\-]+', '_'
    $s = $s -replace '_+', '_'
    $s = $s -replace '^[._]+', '' -replace '[._]+$', ''
    if ($s) { return $s } else { return 'unnamed' }
}

function Format-LayerStr {
    param([int[]] $Levels)
    if (-not $Levels -or $Levels.Count -eq 0) { return 'layer0' }
    if ($Levels.Count -eq 1) { return "layer$($Levels[0])" }
    $first = $Levels[0]
    $last = $Levels[-1]
    $isContiguous = $true
    for ($i = 0; $i -lt $Levels.Count; $i++) {
        if ($Levels[$i] -ne ($first + $i)) { $isContiguous = $false; break }
    }
    if ($isContiguous) {
        return "layers$first-$last"
    } else {
        return "layers" + ($Levels -join '_')
    }
}

function Test-IdealPack {
    param($PsetObj, $ExtraDefs)
    $val = $null
    if ($ExtraDefs -and $ExtraDefs.ContainsKey('container_ideal_fill_enable')) {
        $val = $ExtraDefs['container_ideal_fill_enable']
    } elseif ($PsetObj -and $PsetObj.PSObject.Properties['container_ideal_fill_enable']) {
        $val = $PsetObj.container_ideal_fill_enable
    }
    if ($null -eq $val) { return $false }
    if ($val -is [bool]) { return $val }
    return ([string]$val).Trim().ToLower() -in @('true', '1')
}

function Invoke-AutoCropImage {
    param(
        [Parameter(Mandatory=$true)]
        [string]$ImagePath,
        [int]$Padding = 30
    )

    if (-not (Test-Path -LiteralPath $ImagePath)) { return $false }

    try {
        Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    } catch {
        return $false
    }

    if (-not ([System.Management.Automation.PSTypeName]'AmmoBoxCropper').Type) {
        try {
            Add-Type -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public class AmmoBoxCropper {
    public static bool CropImage(string path, int padding) {
        if (!File.Exists(path)) return false;
        try {
            byte[] fileBytes = File.ReadAllBytes(path);
            using (var ms = new MemoryStream(fileBytes))
            using (var bmp = new Bitmap(ms)) {
                int w = bmp.Width;
                int h = bmp.Height;
                if (w <= 0 || h <= 0) return false;

                Color c0 = bmp.GetPixel(0, 0);
                Color c1 = bmp.GetPixel(w - 1, 0);
                Color c2 = bmp.GetPixel(0, h - 1);
                Color c3 = bmp.GetPixel(w - 1, h - 1);

                Color bg = c0;
                if (c1 == c2 || c1 == c3) bg = c1;
                else if (c2 == c3) bg = c2;

                int bgR = bg.R, bgG = bg.G, bgB = bg.B;

                BitmapData data = bmp.LockBits(
                    new Rectangle(0, 0, w, h),
                    ImageLockMode.ReadOnly,
                    PixelFormat.Format32bppArgb
                );
                int byteCount = Math.Abs(data.Stride) * h;
                byte[] pixels = new byte[byteCount];
                Marshal.Copy(data.Scan0, pixels, 0, byteCount);
                bmp.UnlockBits(data);

                int stride = data.Stride;
                int minX = w, minY = h, maxX = -1, maxY = -1;

                for (int y = 0; y < h; y++) {
                    int rowOffset = y * stride;
                    for (int x = 0; x < w; x++) {
                        int idx = rowOffset + (x * 4);
                        int b = pixels[idx];
                        int g = pixels[idx + 1];
                        int r = pixels[idx + 2];
                        if (Math.Abs(r - bgR) > 5 || Math.Abs(g - bgG) > 5 || Math.Abs(b - bgB) > 5) {
                            if (x < minX) minX = x;
                            if (x > maxX) maxX = x;
                            if (y < minY) minY = y;
                            if (y > maxY) maxY = y;
                        }
                    }
                }

                if (maxX < minX || maxY < minY) return false;

                int cropX = Math.Max(0, minX - padding);
                int cropY = Math.Max(0, minY - padding);
                int cropW = Math.Min(w - cropX, (maxX - minX + 1) + (2 * padding));
                int cropH = Math.Min(h - cropY, (maxY - minY + 1) + (2 * padding));

                if (cropX == 0 && cropY == 0 && cropW == w && cropH == h) return false;

                Rectangle cropRect = new Rectangle(cropX, cropY, cropW, cropH);
                using (var cropped = bmp.Clone(cropRect, bmp.PixelFormat)) {
                    cropped.Save(path, ImageFormat.Png);
                }
                return true;
            }
        } catch {
            return false;
        }
    }
}
"@ -ReferencedAssemblies "System.Drawing" -ErrorAction Stop
        } catch {
            return $false
        }
    }

    try {
        $resolved = (Resolve-Path -LiteralPath $ImagePath).Path
        return [AmmoBoxCropper]::CropImage($resolved, $Padding)
    } catch {
        return $false
    }
}

# ============================================================
#  Config File Parser & Cartesian Product Engine
# ============================================================

function Parse-ConfigFile {
    param([string] $FilePath)

    $rawLines = Get-Content -LiteralPath $FilePath -Encoding UTF8 -ErrorAction Stop
    $lines = @()
    foreach ($ln in $rawLines) {
        $clean = $ln.Trim()
        if ($clean.StartsWith('#') -or $clean.StartsWith('//')) { continue }
        $inlineHash = $clean.IndexOf('#')
        if ($inlineHash -ge 0) { $clean = $clean.Substring(0, $inlineHash).Trim() }
        $inlineSlash = $clean.IndexOf('//')
        if ($inlineSlash -ge 0) { $clean = $clean.Substring(0, $inlineSlash).Trim() }
        $lines += $clean
    }

    $presets        = @()
    $cartridges     = @()
    $arrangements   = @()
    $patterns       = @()
    $outputParts    = @()
    $preview        = $null
    $cropPreview    = $null
    $cropPadding    = $null
    $zip            = $null
    $overwrite      = $null
    $deleteAfterZip = $null
    $scalars        = [ordered]@{}
    $combinations   = [ordered]@{}

    $i = 0
    while ($i -lt $lines.Count) {
        $line = $lines[$i]
        if ([string]::IsNullOrWhiteSpace($line)) { $i++; continue }

        # Match key = { ... } block syntax
        if ($line -match '^([\w\.-]+)\s*=\s*\{(?:\s*(.*))?$') {
            $rawKey = $Matches[1].Trim()
            $key = $rawKey.ToLower()
            $rest = if ($Matches.Count -gt 2 -and $Matches[2]) { $Matches[2].Trim() } else { '' }
            $items = @()

            if ($rest.Contains('}')) {
                $inside = $rest.Substring(0, $rest.IndexOf('}')).Trim()
                $parts = $inside -split '[\s,]+'
                foreach ($p in $parts) { if (-not [string]::IsNullOrWhiteSpace($p)) { $items += $p.Trim() } }
                $i++
            } else {
                if (-not [string]::IsNullOrWhiteSpace($rest)) { $items += $rest }
                $i++
                while ($i -lt $lines.Count) {
                    $ln = $lines[$i]
                    if ($ln.Contains('}')) {
                        $before = $ln.Substring(0, $ln.IndexOf('}')).Trim()
                        if (-not [string]::IsNullOrWhiteSpace($before)) {
                            $parts = $before -split '[\s,]+'
                            foreach ($p in $parts) { if (-not [string]::IsNullOrWhiteSpace($p)) { $items += $p.Trim() } }
                        }
                        $i++
                        break
                    } else {
                        if (-not [string]::IsNullOrWhiteSpace($ln)) {
                            if ($ln.Contains(',')) {
                                foreach ($it in ($ln -split ',')) {
                                    if (-not [string]::IsNullOrWhiteSpace($it)) { $items += $it.Trim() }
                                }
                            } else {
                                $items += $ln.Trim()
                            }
                        }
                        $i++
                    }
                }
            }

            if ($key -in @('shelltype', 'cartridge', 'cartridges', 'shell', 'selected_cartridge_name')) {
                $cartridges = $items
            } elseif ($key -in @('arrangement', 'arrangements', 'layout', 'layouts')) {
                $arrangements = $items
            } elseif ($key -in @('pattern', 'patterns', 'packing_pattern')) {
                $patterns = $items
            } elseif ($key -in @('output', 'parts', 'output_parts')) {
                $outputParts = $items
            } elseif ($key -in @('preset', 'presets')) {
                $presets = $items
            } else {
                # Custom multi-combination block, e.g. locking_latch_enable = { true, false }
                $typedItems = @()
                foreach ($it in $items) {
                    if ($it.ToLower() -eq 'true') { $typedItems += $true }
                    elseif ($it.ToLower() -eq 'false') { $typedItems += $false }
                    elseif ($it -match '^-?\d+$') { $typedItems += [int]$it }
                    elseif ($it -match '^-?\d+\.\d+$') { $typedItems += [double]$it }
                    else { $typedItems += $it }
                }
                $combinations[$rawKey] = $typedItems
            }
            continue
        }

        # Match key = value scalar assignment
        if ($line -match '^([\w\.-]+)\s*=\s*(.+)$') {
            $rawKey = $Matches[1].Trim()
            $key = $rawKey.ToLower()
            $val = $Matches[2].Trim()

            if ($key -in @('shelltype', 'cartridge', 'selected_cartridge_name')) {
                $cartridges = @($val)
            } elseif ($key -in @('arrangement', 'layout')) {
                $arrangements = @($val)
            } elseif ($key -in @('pattern', 'packing_pattern')) {
                $patterns = @($val)
            } elseif ($key -in @('preset', 'presets')) {
                $presets = @($val)
            } elseif ($key -eq 'preview') {
                $preview = ($val.ToLower() -in @('true', '1'))
            } elseif ($key -in @('crop_preview', 'crop_previews', 'croppreview', 'autocrop', 'auto_crop')) {
                $cropPreview = ($val.ToLower() -in @('true', '1'))
            } elseif ($key -in @('crop_padding', 'croppadding', 'preview_padding')) {
                $cropPadding = [int]$val
            } elseif ($key -eq 'zip') {
                $zip = ($val.ToLower() -in @('true', '1'))
            } elseif ($key -in @('overwrite', 'force')) {
                $overwrite = ($val.ToLower() -in @('true', '1'))
            } elseif ($key -in @('delete_after_zip', 'deleteafterzip')) {
                $deleteAfterZip = ($val.ToLower() -in @('true', '1'))
            } else {
                if ($val.ToLower() -eq 'true') { $scalars[$rawKey] = $true }
                elseif ($val.ToLower() -eq 'false') { $scalars[$rawKey] = $false }
                elseif ($val -match '^-?\d+$') { $scalars[$rawKey] = [int]$val }
                elseif ($val -match '^-?\d+\.\d+$') { $scalars[$rawKey] = [double]$val }
                else { $scalars[$rawKey] = $val }
            }
            $i++
            continue
        }

        $i++
    }

    return @{
        Presets        = $presets
        Cartridges     = $cartridges
        Arrangements   = $arrangements
        Patterns       = $patterns
        OutputParts    = $outputParts
        Preview        = $preview
        CropPreview    = $cropPreview
        CropPadding    = $cropPadding
        Zip            = $zip
        Overwrite      = $overwrite
        DeleteAfterZip = $deleteAfterZip
        Scalars        = $scalars
        Combinations   = $combinations
    }
}

function Get-CartesianProduct {
    param([hashtable] $DictOfLists)
    $keys = @($DictOfLists.Keys)
    if ($keys.Count -eq 0) { return @(@{}) }

    $result = @(@{})
    foreach ($k in $keys) {
        $vals = @($DictOfLists[$k])
        $newResult = @()
        foreach ($r in $result) {
            foreach ($v in $vals) {
                $copy = [ordered]@{}
                foreach ($ex in $r.Keys) { $copy[$ex] = $r[$ex] }
                $copy[$k] = $v
                $newResult += $copy
            }
        }
        $result = $newResult
    }
    return $result
}

# ============================================================
#  Validate Environment & OpenSCAD Binary
# ============================================================

if ([string]::IsNullOrWhiteSpace($OpenScadPath) -or -not (Test-Path -LiteralPath $OpenScadPath)) {
    $candidates = @(
        'C:\Program Files\OpenSCAD (Nightly)\openscad.com',
        'C:\Program Files\OpenSCAD (Nightly)\openscad.exe',
        'C:\Program Files\OpenSCAD\openscad.com',
        'C:\Program Files\OpenSCAD\openscad.exe',
        '/opt/openscad-nightly/openscad.com',
        '/opt/openscad-nightly/openscad.exe'
    )
    $found = $null
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) { $found = $c; break }
    }
    if ($found) {
        $OpenScadPath = $found
    } elseif (-not (Test-Path -LiteralPath $OpenScadPath)) {
        throw "OpenSCAD executable not found at '$OpenScadPath'. Pass -OpenScadPath to override."
    }
}
$scad = (Resolve-Path -LiteralPath $ScadFile).Path
$scadDir = Split-Path -Parent $scad

foreach ($dep in 'cartridge_db.scad', 'qr.scad', 'honeycomb.scad', 'ammocan_db.scad') {
    if (-not (Test-Path -LiteralPath (Join-Path $scadDir $dep))) {
        Write-Warning "'$dep' is not beside $([IO.Path]::GetFileName($scad)) - OpenSCAD resolves include/use relative to the .scad file and may fail."
    }
}

# Auto-detect Wine if running Windows binary on Linux/macOS
$UseWine = $false
$WineBin = $null
$isWin = ($PSVersionTable.PSEdition -ne 'Core') -or $IsWindows
if (-not $isWin -and ($OpenScadPath -match '\.(exe|com)$')) {
    $wineCandidates = @(
        '/usr/bin/wine',
        '/opt/wine-stable/bin/wine',
        '/usr/lib/wine/wine64',
        '/usr/lib/wine/wine',
        '/bin/wine'
    )
    foreach ($cand in $wineCandidates) {
        if (Test-Path -LiteralPath $cand) { $WineBin = $cand; break }
    }
    if (-not $WineBin) {
        $wineCmd = Get-Command 'wine' -ErrorAction SilentlyContinue
        if ($wineCmd) { $WineBin = $wineCmd.Source }
        else { $WineBin = 'wine' }
    }
    $UseWine = $true
}

function Get-OpenScadHelp {
    param([string] $Exe)
    $o = [IO.Path]::GetTempFileName()
    $e = [IO.Path]::GetTempFileName()
    try {
        if ($UseWine) {
            Start-Process -FilePath $WineBin -ArgumentList @($Exe, '--help') `
                          -NoNewWindow -Wait `
                          -RedirectStandardOutput $o -RedirectStandardError $e | Out-Null
        } else {
            Start-Process -FilePath $Exe -ArgumentList '--help' `
                          -NoNewWindow -Wait `
                          -RedirectStandardOutput $o -RedirectStandardError $e | Out-Null
        }
        return ((Get-Content -LiteralPath $o -Raw -ErrorAction SilentlyContinue),
                (Get-Content -LiteralPath $e -Raw -ErrorAction SilentlyContinue)) -join "`n"
    } catch {
        Write-Warning "Could not run '$Exe --help': $($_.Exception.Message)"
        return ''
    } finally {
        Remove-Item -LiteralPath $o, $e -Force -ErrorAction SilentlyContinue
    }
}

$backendArgs = @()
switch ($Backend) {
    'backend' { $backendArgs = @('--backend=Manifold') }
    'enable'  { $backendArgs = @('--enable=manifold') }
    'none'    { $backendArgs = @() }
    default {
        $helpText = Get-OpenScadHelp -Exe $OpenScadPath
        if ($helpText -match '--backend') {
            $backendArgs = @('--backend=Manifold')
        } elseif ($helpText -match '--enable[^\r\n]*manifold') {
            $backendArgs = @('--enable=manifold')
        } else {
            Write-Warning ('Could not detect Manifold engine switch in --help. ' +
                'Renders will use the default engine. Force it with -Backend backend or -Backend enable.')
        }
    }
}

Write-Host "OpenSCAD command : $(if ($UseWine) { "$WineBin $OpenScadPath" } else { $OpenScadPath })"
Write-Host "Rendering engine : $(if ($backendArgs) { $backendArgs[0] } else { 'default (CGAL)' })"

if ($ManifoldOnly -and ($backendArgs.Count -eq 0)) {
    Write-Host "`nError: Manifold backend is required (-ManifoldOnly was specified), but the detected OpenSCAD binary does not support Manifold." -ForegroundColor Red
    exit 1
}

$ext = switch ($Format) { 'binstl' { 'stl' } 'asciistl' { 'stl' } default { $Format } }

# ============================================================
#  Part Table Definitions
# ============================================================

$allParts = @(
    [pscustomobject]@{ Key='lid_pip';                 Render='lid_pip';                 BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='lid_with_backing';        Render='lid_with_backing';        BoxBack=$false; LidBack=$true;  RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_no_backing';          Render='lid_no_backing';          BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_labels';              Render='lid_labels';              BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_backing';             Render='lid_backing';             BoxBack=$false; LidBack=$true;  RequiresLatch=$false }
    [pscustomobject]@{ Key='latches_multimaterial';   Render='latches_multimaterial';   BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='latches_plated';          Render='latches_plated';          BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='box_with_backing';        Render='box_with_backing';        BoxBack=$true;  LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='box_no_backing';          Render='box_no_backing';          BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='box_labels';              Render='box_labels';              BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='box_backing';             Render='box_backing';             BoxBack=$true;  LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='stacking_lip';            Render='stacking_lip';            BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='tri_can_preview';         Render='tri_can_preview';         BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lapping_cartridge';       Render='lapping_cartridge';       BoxBack=$false; LidBack=$false; RequiresLatch=$false }

    # Legacy aliases (fully preserved for workflow backwards compatibility)
    [pscustomobject]@{ Key='box';                     Render='box';                     BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='box_backed';              Render='box_backed';              BoxBack=$true;  LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lid';                     Render='lid';                     BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_backed';              Render='lid_backed';              BoxBack=$false; LidBack=$true;  RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_only';                Render='lid_only';                BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_only_backed';         Render='lid_only_backed';         BoxBack=$false; LidBack=$true;  RequiresLatch=$false }
    [pscustomobject]@{ Key='lid_with_latches';        Render='lid';                     BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='lid_without_latches';     Render='lid_only';                BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='latches_only';            Render='latches_only';            BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='latches_in_lid_position'; Render='latches_in_lid_position'; BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='locking_latch';           Render='latches_only';            BoxBack=$false; LidBack=$false; RequiresLatch=$true  }
    [pscustomobject]@{ Key='lip';                     Render='lip';                     BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='plated_main';             Render='plated_main';             BoxBack=$false; LidBack=$false; RequiresLatch=$false }
    [pscustomobject]@{ Key='plated_all';              Render='plated_all';              BoxBack=$false; LidBack=$false; RequiresLatch=$false }
)

$defaultPartKeys = @(
    'box_no_backing', 'box_with_backing', 'box_labels', 'box_backing',
    'lid_pip', 'lid_no_backing', 'lid_with_backing', 'lid_labels', 'lid_backing',
    'latches_plated', 'latches_multimaterial', 'stacking_lip', 'lapping_cartridge'
)

# ============================================================
#  Config File Parsing & Precedence Resolution
# ============================================================

$fileCfg = $null
if ($Config) {
    if (-not (Test-Path -LiteralPath $Config)) {
        throw "Config file '$Config' not found."
    }
    $fileCfg = Parse-ConfigFile -FilePath (Resolve-Path -LiteralPath $Config).Path
    Write-Host "Loaded config file: $Config" -ForegroundColor Cyan
}

$effectiveCartridges = if ($PSBoundParameters.ContainsKey('ShellType') -and $ShellType) {
    $ShellType
} elseif ($fileCfg -and $fileCfg.Cartridges -and $fileCfg.Cartridges.Count -gt 0) {
    $fileCfg.Cartridges
} else {
    $null
}

$effectiveArrangements = if ($PSBoundParameters.ContainsKey('Arrangement') -and $Arrangement) {
    $Arrangement
} elseif ($fileCfg -and $fileCfg.Arrangements -and $fileCfg.Arrangements.Count -gt 0) {
    $fileCfg.Arrangements
} else {
    $null
}

$effectivePatterns = if ($PSBoundParameters.ContainsKey('Pattern') -and $Pattern) {
    if ($Pattern -eq 'both') { @('hex', 'square') } else { @($Pattern) }
} elseif ($fileCfg -and $fileCfg.Patterns -and $fileCfg.Patterns.Count -gt 0) {
    $pats = @()
    foreach ($p in $fileCfg.Patterns) {
        if ($p -eq 'both') { $pats += @('hex', 'square') } else { $pats += $p }
    }
    $pats
} else {
    @('hex', 'square')
}

$effectivePartKeys = if ($PSBoundParameters.ContainsKey('Only') -and $Only) {
    $Only
} elseif ($AllParts) {
    @($allParts | ForEach-Object { $_.Key })
} elseif ($fileCfg -and $fileCfg.OutputParts -and $fileCfg.OutputParts.Count -gt 0) {
    $fileCfg.OutputParts
} else {
    $defaultPartKeys
}

$partTable = @($allParts | Where-Object { $effectivePartKeys -contains $_.Key })

$doPreview = if ($PSBoundParameters.ContainsKey('Preview')) {
    [bool]$Preview
} elseif ($fileCfg -and ($null -ne $fileCfg.Preview)) {
    [bool]$fileCfg.Preview
} else {
    $false
}

$doCropPreview = if ($PSBoundParameters.ContainsKey('NoCropPreview')) {
    (-not [bool]$NoCropPreview)
} elseif ($PSBoundParameters.ContainsKey('CropPreview')) {
    [bool]$CropPreview
} elseif ($fileCfg -and ($null -ne $fileCfg.CropPreview)) {
    [bool]$fileCfg.CropPreview
} else {
    $true
}

$previewPadding = if ($PSBoundParameters.ContainsKey('CropPadding')) {
    [int]$CropPadding
} elseif ($fileCfg -and ($null -ne $fileCfg.CropPadding)) {
    [int]$fileCfg.CropPadding
} else {
    30
}

$doZip = if ($PSBoundParameters.ContainsKey('Zip')) {
    [bool]$Zip
} elseif ($fileCfg -and ($null -ne $fileCfg.Zip)) {
    [bool]$fileCfg.Zip
} else {
    $false
}

$isOverwrite = if ($PSBoundParameters.ContainsKey('Force')) {
    [bool]$Force
} elseif ($fileCfg -and ($null -ne $fileCfg.Overwrite)) {
    [bool]$fileCfg.Overwrite
} else {
    $false
}

$doDeleteAfterZip = if ($PSBoundParameters.ContainsKey('DeleteAfterZip')) {
    [bool]$DeleteAfterZip
} elseif ($fileCfg -and ($null -ne $fileCfg.DeleteAfterZip)) {
    [bool]$fileCfg.DeleteAfterZip
} else {
    $false
}
if ($doDeleteAfterZip) { $doZip = $true }

$extraDefines = [ordered]@{}
if ($fileCfg -and $fileCfg.Scalars) {
    foreach ($k in $fileCfg.Scalars.Keys) {
        $extraDefines[$k] = $fileCfg.Scalars[$k]
    }
}
if ($Define) {
    foreach ($k in $Define.Keys) {
        $extraDefines[$k] = $Define[$k]
    }
}

$comboProduct = if ($fileCfg -and $fileCfg.Combinations -and $fileCfg.Combinations.Count -gt 0) {
    Get-CartesianProduct -DictOfLists $fileCfg.Combinations
} else {
    @(@{})
}

# ============================================================
#  Ideal Tiers Probing
# ============================================================

function Get-IdealTiers {
    param(
        [string] $PName,
        [hashtable] $PDefs,
        [hashtable] $ExtraDefs,
        [hashtable] $BaseDefs
    )
    $tempEcho = [IO.Path]::GetTempFileName()
    try {
        $psi = [System.Diagnostics.ProcessStartInfo]::new()
        $tokens = New-Object System.Collections.Generic.List[string]
        foreach ($b in $backendArgs) { $tokens.Add($b) }
        if ($PName) {
            $tokens.Add('-p'); $tokens.Add($PresetFile)
            $tokens.Add('-P'); $tokens.Add($PName)
        }
        $tokens.Add('-D'); $tokens.Add('render_part="none"')
        if ($BaseDefs) {
            foreach ($k in $BaseDefs.Keys) {
                $tokens.Add('-D')
                $tokens.Add(('{0}={1}' -f $k, (ConvertTo-ScadLiteral $BaseDefs[$k])))
            }
        }
        if ($ExtraDefs) {
            foreach ($k in $ExtraDefs.Keys) {
                $tokens.Add('-D')
                $tokens.Add(('{0}={1}' -f $k, (ConvertTo-ScadLiteral $ExtraDefs[$k])))
            }
        }
        $tokens.Add('-o'); $tokens.Add($tempEcho)
        $tokens.Add($scad)

        $argStr = (($tokens | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
        if ($UseWine) {
            $psi.FileName = $WineBin
            $psi.Arguments = "`"$OpenScadPath`" $argStr"
            $psi.EnvironmentVariables['WINEDEBUG'] = '-all'
        } else {
            $psi.FileName = $OpenScadPath
            $psi.Arguments = $argStr
        }
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardError = $true
        $psi.RedirectStandardOutput = $true

        $p = [System.Diagnostics.Process]::Start($psi)
        $errTask = $p.StandardError.ReadToEndAsync()
        $outTask = $p.StandardOutput.ReadToEndAsync()
        [void]$p.WaitForExit(60000)

        $content = if (Test-Path -LiteralPath $tempEcho) {
            Get-Content -LiteralPath $tempEcho -Raw -Encoding UTF8
        } else {
            $errTask.Result + "`n" + $outTask.Result
        }

        $tierPattern = [regex]'Tier\s+(\d+)\s*\([^)]*\):\s*(?:(\d+)rx(\d+)c|(\d+)x(\d+))\s+pockets\s*=\s*(\d+)\s+rds/box'
        $matches = $tierPattern.Matches($content)
        if ($matches.Count -eq 0) { return $null }

        $tierLevels = [ordered]@{}
        $tierInfo   = [ordered]@{}
        foreach ($m in $matches) {
            $k = [int]$m.Groups[1].Value
            $rds = [int]$m.Groups[6].Value
            if ($m.Groups[2].Success -and $m.Groups[3].Success) {
                $r = [int]$m.Groups[2].Value
                $c = [int]$m.Groups[3].Value
            } else {
                $r = [int]$m.Groups[4].Value
                $c = [int]$m.Groups[5].Value
            }
            $key = "{0}_{1}" -f $r, $c
            if (-not $tierLevels.Contains($key)) {
                $tierLevels[$key] = New-Object System.Collections.Generic.List[int]
                $tierInfo[$key] = [pscustomobject]@{
                    TierIdx = $k
                    Rows    = $r
                    Cols    = $c
                    Rounds  = $rds
                }
            }
            $tierLevels[$key].Add($k)
        }

        $unique = New-Object System.Collections.Generic.List[object]
        foreach ($key in $tierInfo.Keys) {
            $info = $tierInfo[$key]
            $levels = $tierLevels[$key].ToArray()
            $layerStr = Format-LayerStr $levels
            $unique.Add([pscustomobject]@{
                TierIdx  = $info.TierIdx
                Rows     = $info.Rows
                Cols     = $info.Cols
                Rounds   = $info.Rounds
                Layers   = $levels
                LayerStr = $layerStr
            })
        }
        return $unique
    } catch {
        Write-Warning "Could not probe ideal tiers: $_"
        return $null
    } finally {
        if (Test-Path -LiteralPath $tempEcho) {
            Remove-Item -LiteralPath $tempEcho -Force -ErrorAction SilentlyContinue
        }
    }
}

# ============================================================
#  Resolve Targets
# ============================================================

$targets = New-Object System.Collections.Generic.List[object]

$presetsToRun = if ($Preset -and $Preset.Count -gt 0) { $Preset } elseif ($fileCfg.Presets) { $fileCfg.Presets } else { @() }

if ($presetsToRun -and $presetsToRun.Count -gt 0) {
    if (-not (Test-Path -LiteralPath $PresetFile)) {
        throw "Preset file '$PresetFile' not found."
    }
    $presetRaw = Get-Content -LiteralPath $PresetFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $presetMap = $presetRaw.parameterSets

    $tierCache = @{}

    foreach ($rawPname in $presetsToRun) {
        $pname = $rawPname
        if (-not $presetMap.PSObject.Properties[$pname]) {
            # Flexible match: case-insensitive and leading-dot-insensitive fallback
            $matched = $null
            foreach ($prop in $presetMap.PSObject.Properties) {
                if ($prop.Name.ToLower() -eq $pname.ToLower() -or
                    $prop.Name.TrimStart('.').ToLower() -eq $pname.TrimStart('.').ToLower()) {
                    $matched = $prop.Name
                    break
                }
            }
            if ($matched) {
                $pname = $matched
            } else {
                Write-Warning "Preset '$rawPname' not found in $PresetFile, skipping."
                continue
            }
        }
        $psetObj = $presetMap.$pname

        $pDefs = [ordered]@{}
        foreach ($prop in $psetObj.PSObject.Properties) {
            $pDefs[$prop.Name] = $prop.Value
        }

        foreach ($combo in $comboProduct) {
            $mergedDefs = [ordered]@{}
            foreach ($k in $extraDefines.Keys) { $mergedDefs[$k] = $extraDefines[$k] }
            foreach ($k in $combo.Keys) { $mergedDefs[$k] = $combo[$k] }

            $cart = if ($mergedDefs.Contains('selected_cartridge_name')) { [string]$mergedDefs['selected_cartridge_name'] }
                    elseif ($psetObj.selected_cartridge_name) { [string]$psetObj.selected_cartridge_name }
                    else { '9x19mm' }
            $pat  = if ($mergedDefs.Contains('packing_pattern')) { [string]$mergedDefs['packing_pattern'] }
                    elseif ($psetObj.packing_pattern) { [string]$psetObj.packing_pattern }
                    else { 'hex' }
            $r    = if ($mergedDefs.Contains('box_rows')) { [int]$mergedDefs['box_rows'] }
                    elseif ($psetObj.box_rows) { [int]$psetObj.box_rows }
                    else { 10 }
            $c    = if ($mergedDefs.Contains('box_columns')) { [int]$mergedDefs['box_columns'] }
                    elseif ($psetObj.box_columns) { [int]$psetObj.box_columns }
                    else { 10 }

            if (Test-IdealPack $psetObj $mergedDefs) {
                $cacheKey = "{0}_{1}_{2}_{3}_{4}" -f $pname, $cart, $pat, $r, $c
                $uniqueTiers = if ($tierCache.ContainsKey($cacheKey)) {
                    $tierCache[$cacheKey]
                } else {
                    $ut = Get-IdealTiers -PName $pname -PDefs $pDefs -ExtraDefs $mergedDefs
                    $tierCache[$cacheKey] = $ut
                    if ($ut -and $ut.Count -gt 0) {
                        Write-Host ("Preset '{0}' has ideal fill enabled: discovered {1} unique tier(s):" -f $pname, $ut.Count) -ForegroundColor Cyan
                        foreach ($t in $ut) {
                            Write-Host ("  -> {0} (Tier {1}): {2}rx{3}c ({4} rds/box)" -f $t.LayerStr, $t.TierIdx, $t.Rows, $t.Cols, $t.Rounds) -ForegroundColor Cyan
                        }
                    }
                    $ut
                }

                if ($uniqueTiers -and $uniqueTiers.Count -gt 0) {
                    foreach ($ut in $uniqueTiers) {
                        $targets.Add([pscustomobject]@{
                            Cartridge     = $cart
                            Pattern       = $pat
                            Rows          = $ut.Rows
                            Cols          = $ut.Cols
                            Tag           = "{0}rx{1}c" -f $ut.Rows, $ut.Cols
                            PresetName    = $pname
                            PresetDefs    = $pDefs
                            IdealFillTier = $ut.TierIdx
                            BaseRows      = $r
                            BaseCols      = $c
                            IsIdeal       = $true
                            LayerStr      = $ut.LayerStr
                            Layers        = $ut.Layers
                            ComboDefs     = $combo
                        })
                    }
                    continue
                }
            }

            $targets.Add([pscustomobject]@{
                Cartridge   = $cart
                Pattern     = $pat
                Rows        = $r
                Cols        = $c
                Tag         = "{0}rx{1}c" -f $r, $c
                PresetName  = $pname
                PresetDefs  = $pDefs
                ComboDefs   = $combo
            })
        }
    }
} elseif ($effectiveCartridges -and $effectiveArrangements) {
    $layouts = @(
        foreach ($a in $effectiveArrangements) {
            $r = 0; $c = 0
            if ($a -match '^\s*(\d+)\s*c[xX*]?\s*(\d+)\s*r\s*$') {
                $c = [int]$Matches[1]; $r = [int]$Matches[2]
            } elseif ($a -match '^\s*(\d+)\s*(?:rx|r|[xX*])\s*(\d+)\s*c?\s*$') {
                $r = [int]$Matches[1]; $c = [int]$Matches[2]
            } else {
                throw "Arrangement '$a' is not ROWSxCOLS or #rx#c, e.g. 10rx12c, 10x12."
            }
            if ($r -lt 1 -or $r -gt 40 -or $c -lt 1 -or $c -gt 40) {
                throw "Arrangement '$a' is outside the 1-40 range ammo_box.scad allows for box_rows / box_columns."
            }
            [pscustomobject]@{ Rows = $r; Cols = $c; Tag = "{0}rx{1}c" -f $r, $c }
        }
    )

    foreach ($cart in $effectiveCartridges) {
        foreach ($pat in $effectivePatterns) {
            foreach ($lay in $layouts) {
                foreach ($combo in $comboProduct) {
                    $mergedDefs = [ordered]@{}
                    foreach ($k in $extraDefines.Keys) { $mergedDefs[$k] = $extraDefines[$k] }
                    foreach ($k in $combo.Keys) { $mergedDefs[$k] = $combo[$k] }

                    if (Test-IdealPack $null $mergedDefs) {
                        $baseD = [ordered]@{
                            selected_cartridge_name = $cart
                            packing_pattern         = $pat
                            box_rows                = $lay.Rows
                            box_columns             = $lay.Cols
                        }
                        foreach ($k in $mergedDefs.Keys) { $baseD[$k] = $mergedDefs[$k] }
                        $uniqueTiers = Get-IdealTiers -PName $null -PDefs $null -ExtraDefs $mergedDefs -BaseDefs $baseD
                        if ($uniqueTiers -and $uniqueTiers.Count -gt 0) {
                            Write-Host ("Ideal fill enabled for {0} {1} {2}: discovered {3} unique tier(s):" -f $cart, $pat, $lay.Tag, $uniqueTiers.Count) -ForegroundColor Cyan
                            foreach ($ut in $uniqueTiers) {
                                Write-Host ("  -> {0} (Tier {1}): {2}rx{3}c ({4} rds/box)" -f $ut.LayerStr, $ut.TierIdx, $ut.Rows, $ut.Cols, $ut.Rounds) -ForegroundColor Cyan
                                $targets.Add([pscustomobject]@{
                                    Cartridge     = $cart
                                    Pattern       = $pat
                                    Rows          = $ut.Rows
                                    Cols          = $ut.Cols
                                    Tag           = "{0}rx{1}c" -f $ut.Rows, $ut.Cols
                                    PresetName    = $null
                                    PresetDefs    = @{}
                                    IdealFillTier = $ut.TierIdx
                                    BaseRows      = $lay.Rows
                                    BaseCols      = $lay.Cols
                                    IsIdeal       = $true
                                    LayerStr      = $ut.LayerStr
                                    Layers        = $ut.Layers
                                    ComboDefs     = $combo
                                })
                            }
                            continue
                        }
                    }

                    $targets.Add([pscustomobject]@{
                        Cartridge   = $cart
                        Pattern     = $pat
                        Rows        = $lay.Rows
                        Cols        = $lay.Cols
                        Tag         = $lay.Tag
                        PresetName  = $null
                        PresetDefs  = @{}
                        ComboDefs   = $combo
                    })
                }
            }
        }
    }
} elseif ($CleanManifest) {
    # Standalone manifest clean requested
} else {
    throw "Must provide either -ShellType and -Arrangement (via CLI or -Config), or -Preset."
}

if ($targets.Count -eq 0) {
    if ($CleanManifest) {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $existingMap = [ordered]@{}
        if (Test-Path -LiteralPath $manifest) {
            try {
                $imported = Import-Csv -LiteralPath $manifest -Encoding UTF8
                foreach ($row in $imported) {
                    $k = if ($row.File) { $row.File } else { $row.Name }
                    if ($k) { $existingMap[$k] = $row }
                }
            } catch {
                Write-Warning "Could not read existing manifest.csv: $_"
            }
        }
        $pruned = [ordered]@{}
        foreach ($k in $existingMap.Keys) {
            $row = $existingMap[$k]
            $keep = $false
            if ($row.File -and (Test-Path -LiteralPath $row.File)) {
                $keep = $true
            } else {
                $fPath = [string]$row.File
                $fName = [IO.Path]::GetFileName($fPath)
                $curr = [IO.Path]::GetDirectoryName($fPath)
                while ($curr -and $curr.Length -ge $root.Length) {
                    $zips = Get-ChildItem -LiteralPath $curr -Filter '*.zip' -File -ErrorAction SilentlyContinue
                    foreach ($z in $zips) {
                        try {
                            $testZf = [System.IO.Compression.ZipFile]::OpenRead($z.FullName)
                            foreach ($entry in $testZf.Entries) {
                                if ($entry.Name -eq $fName) { $keep = $true; break }
                            }
                            $testZf.Dispose()
                        } catch {}
                        if ($keep) { break }
                    }
                    if ($keep) { break }
                    $curr = [IO.Path]::GetDirectoryName($curr)
                }
            }
            if ($keep) { $pruned[$k] = $row }
        }
        $cleanedCount = $existingMap.Count - $pruned.Count
        $sortedRows = $pruned.Values | Sort-Object Cartridge, Pattern, Layout, Part, Name
        $sortedRows | Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8
        Write-Host "Manifest cleaned: pruned $cleanedCount missing record(s). Kept $($pruned.Count) record(s)." -ForegroundColor Green
        return
    }
    throw "No valid export targets resolved."
}

# ============================================================
#  Build Job List & Packaging Groups
# ============================================================

$root = (New-Item -ItemType Directory -Force -Path $OutputDir).FullName
$logDir = (New-Item -ItemType Directory -Force -Path (Join-Path $root '_logs')).FullName

$jobList  = New-Object System.Collections.Generic.List[object]
$packages = [ordered]@{}

foreach ($tgt in $targets) {
    $cartSafe = Get-SafeName $tgt.Cartridge
    $isIdeal = [bool]($tgt.PSObject.Properties['IsIdeal'] -and $tgt.IsIdeal)
    $comboDefs = if ($tgt.PSObject.Properties['ComboDefs']) { $tgt.ComboDefs } else { @{} }

    $hasLatch = $true
    $subfolderParts = @()
    if ($comboDefs -and $comboDefs.Contains('locking_latch_enable')) {
        $lVal = [string]$comboDefs['locking_latch_enable']
        $hasLatch = ($lVal.Trim().ToLower() -in @('true', '1'))
        $subfolderParts += if ($hasLatch) { 'with_latches' } else { 'no_latches' }
    } elseif ($extraDefines.Contains('locking_latch_enable')) {
        $lVal = [string]$extraDefines['locking_latch_enable']
        $hasLatch = ($lVal.Trim().ToLower() -in @('true', '1'))
        $subfolderParts += if ($hasLatch) { 'with_latches' } else { 'no_latches' }
    } elseif ($tgt.PresetDefs -and $tgt.PresetDefs.Contains('locking_latch_enable')) {
        $lVal = [string]$tgt.PresetDefs['locking_latch_enable']
        $hasLatch = ($lVal.Trim().ToLower() -in @('true', '1'))
    }

    if ($comboDefs) {
        foreach ($ck in $comboDefs.Keys) {
            if ($ck -ne 'locking_latch_enable') {
                $subfolderParts += "{0}_{1}" -f (Get-SafeName $ck), (Get-SafeName $comboDefs[$ck])
            }
        }
    }
    $comboSubfolder = if ($subfolderParts.Count -gt 0) { $subfolderParts -join '_' } else { $null }

    if ($isIdeal) {
        $packSlug = if ($tgt.PresetName) { Get-SafeName $tgt.PresetName } else { "{0}_{1}rx{2}c" -f $tgt.Pattern, $tgt.BaseRows, $tgt.BaseCols }
        $packFolder = if ($packSlug.ToLower().StartsWith('ideal_')) { $packSlug } else { "ideal_pack_$packSlug" }
        $layerSub = "{0}_{1}" -f $tgt.LayerStr, $tgt.Tag
        $stemPrefix = '{0}_{1}_{2}_{3}' -f $cartSafe, $tgt.Pattern, $tgt.LayerStr, $tgt.Tag

        # Directory split for combinations is moved outside the ideal pack folder
        $idealPackRoot = if ($comboSubfolder) {
            Join-Path (Join-Path (Join-Path $root $cartSafe) $comboSubfolder) $packFolder
        } else {
            Join-Path (Join-Path $root $cartSafe) $packFolder
        }

        $subDir = Join-Path $idealPackRoot $layerSub
        [void](New-Item -ItemType Directory -Force -Path $subDir)

        $configStem = "{0}_{1}_{2}" -f $cartSafe, $tgt.Pattern, $packFolder
        if ($comboSubfolder) { $configStem += "_$comboSubfolder" }

        $parentDir = Split-Path -Parent $idealPackRoot
        $zipPath = Join-Path $parentDir "$configStem.zip"
        $previewFile = Join-Path $parentDir ("{0}_{1}_{2}.png" -f $configStem, $tgt.LayerStr, $tgt.Tag)
        $previewJobName = "{0}_{1}_{2}_preview" -f $configStem, $tgt.LayerStr, $tgt.Tag

        $pkgKey = "ideal:$idealPackRoot"
        if (-not $packages.Contains($pkgKey)) {
            $packages[$pkgKey] = [pscustomobject]@{
                Type       = 'ideal'
                Folder     = $idealPackRoot
                ZipPath    = $zipPath
                ConfigStem = $configStem
            }
        }
    } else {
        $stemPrefix = '{0}_{1}_{2}' -f $cartSafe, $tgt.Pattern, $tgt.Tag
        $baseDir = Join-Path (Join-Path $root $cartSafe) "$($tgt.Pattern)_$($tgt.Tag)"
        $subDir = if ($comboSubfolder) { Join-Path $baseDir $comboSubfolder } else { $baseDir }
        [void](New-Item -ItemType Directory -Force -Path $subDir)

        $configStem = "{0}_{1}_{2}" -f $cartSafe, $tgt.Pattern, $tgt.Tag
        if ($comboSubfolder) { $configStem += "_$comboSubfolder" }

        $parentDir = Split-Path -Parent $subDir
        $zipPath = Join-Path $parentDir "$configStem.zip"
        $previewFile = Join-Path $parentDir "$configStem.png"
        $previewJobName = "$($configStem)_preview"

        $pkgKey = "standard:$subDir"
        if (-not $packages.Contains($pkgKey)) {
            $packages[$pkgKey] = [pscustomobject]@{
                Type       = 'standard'
                Folder     = $subDir
                ZipPath    = $zipPath
                ConfigStem = $configStem
            }
        }
    }

    $baseDefs = [ordered]@{}
    if ($tgt.PresetDefs) {
        foreach ($k in $tgt.PresetDefs.Keys) { $baseDefs[$k] = $tgt.PresetDefs[$k] }
    }
    $baseDefs['selected_cartridge_name'] = $tgt.Cartridge
    $baseDefs['packing_pattern']         = $tgt.Pattern
    $baseDefs['box_rows']                = if ($tgt.PSObject.Properties['BaseRows']) { $tgt.BaseRows } else { $tgt.Rows }
    $baseDefs['box_columns']             = if ($tgt.PSObject.Properties['BaseCols']) { $tgt.BaseCols } else { $tgt.Cols }
    $baseDefs['strict_checks']           = [bool]$Strict
    if ($tgt.PSObject.Properties['IdealFillTier']) {
        $baseDefs['ideal_fill_tier']     = $tgt.IdealFillTier
    }
    foreach ($k in $extraDefines.Keys) { $baseDefs[$k] = $extraDefines[$k] }
    if ($comboDefs) {
        foreach ($k in $comboDefs.Keys) { $baseDefs[$k] = $comboDefs[$k] }
    }

    # Queue 1080p 3D Assembly Preview PNG render job if requested
    if ($doPreview) {
        $previewLog = Join-Path $logDir "$previewJobName.log"
        $pTokens = New-Object System.Collections.Generic.List[string]
        foreach ($b in $backendArgs) { $pTokens.Add($b) }
        $pTokens.Add('--imgsize=1920,1080')
        $pTokens.Add('--colorscheme=Cornfield')

        $pDefs = [ordered]@{}
        foreach ($k in $baseDefs.Keys) { $pDefs[$k] = $baseDefs[$k] }
        $pDefs['render_part'] = 'assembly_preview'
        foreach ($k in $pDefs.Keys) {
            $pTokens.Add('-D')
            $pTokens.Add(('{0}={1}' -f $k, (ConvertTo-ScadLiteral $pDefs[$k])))
        }
        $pTokens.Add('-o'); $pTokens.Add($previewFile)
        $pTokens.Add($scad)

        $jobList.Add([pscustomobject]@{
            Name          = $previewJobName
            Cart          = $tgt.Cartridge
            Pattern       = $tgt.Pattern
            Layout        = if ($isIdeal) { "{0}_{1}" -f $tgt.LayerStr, $tgt.Tag } else { $tgt.Tag }
            Part          = 'preview_png'
            Rounds        = $tgt.Rows * $tgt.Cols
            Out           = $previewFile
            Log           = $previewLog
            Cmd           = (($pTokens | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
            IsPreview     = $true
            CropPreview   = $doCropPreview
            CropPadding   = $previewPadding
            ZipPath       = $null
            ArcnameInZip  = $null
        })
    }

    # Queue mesh part exports
    foreach ($p in $partTable) {
        $effPart = $p
        if (-not $hasLatch) {
            if ($p.RequiresLatch) {
                if ($p.Key -eq 'lid_pip' -or $p.Key -eq 'lid_with_latches') {
                    if ($partTable | Where-Object { $_.Key -eq 'lid_no_backing' }) {
                        continue
                    }
                    $effPart = $allParts | Where-Object { $_.Key -eq 'lid_no_backing' } | Select-Object -First 1
                } else {
                    continue
                }
            }
        }

        $outFile = Join-Path $subDir ('{0}_{1}.{2}' -f $stemPrefix, $effPart.Key, $ext)
        $logFile = if ($comboSubfolder) {
            Join-Path $logDir ('{0}_{1}_{2}.log' -f $stemPrefix, (Get-SafeName $comboSubfolder), $effPart.Key)
        } else {
            Join-Path $logDir ('{0}_{1}.log' -f $stemPrefix, $effPart.Key)
        }

        $defs = [ordered]@{}
        foreach ($k in $baseDefs.Keys) { $defs[$k] = $baseDefs[$k] }
        $defs['render_part']      = $effPart.Render
        $defs['text_backing_box'] = $effPart.BoxBack
        $defs['text_backing_lid'] = $effPart.LidBack

        $tokens = New-Object System.Collections.Generic.List[string]
        foreach ($b in $backendArgs) { $tokens.Add($b) }
        if ($HardWarnings) { $tokens.Add('--hardwarnings') }
        $tokens.Add('--export-format'); $tokens.Add($Format)
        foreach ($k in $defs.Keys) {
            $tokens.Add('-D')
            $tokens.Add(('{0}={1}' -f $k, (ConvertTo-ScadLiteral $defs[$k])))
        }
        $tokens.Add('-o'); $tokens.Add($outFile)
        $tokens.Add($scad)

        $partZipName = if ($isIdeal) {
            "{0}/{1}" -f $layerSub, [IO.Path]::GetFileName($outFile)
        } else {
            [IO.Path]::GetFileName($outFile)
        }

        $jobList.Add([pscustomobject]@{
            Name          = '{0}_{1}' -f $stemPrefix, $effPart.Key
            Cart          = $tgt.Cartridge
            Pattern       = $tgt.Pattern
            Layout        = if ($isIdeal) { "{0}_{1}" -f $tgt.LayerStr, $tgt.Tag } else { $tgt.Tag }
            Part          = $effPart.Key
            Rounds        = $tgt.Rows * $tgt.Cols
            Out           = $outFile
            Log           = $logFile
            Cmd           = (($tokens | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
            IsPreview     = $false
            ZipPath       = $zipPath
            ArcnameInZip  = $partZipName
        })
    }
}

$total = $jobList.Count
Write-Host ("`nPlanned  : {0} job(s) across {1} target tier(s) and {2} package(s)." -f `
    $total, $targets.Count, $packages.Count)
Write-Host "Output   : $root`n"

if ($DryRun) {
    foreach ($j in $jobList) {
        if ($UseWine) {
            Write-Host "`"$WineBin`" `"$OpenScadPath`" $($j.Cmd)"
        } else {
            Write-Host "`"$OpenScadPath`" $($j.Cmd)"
        }
    }
    return
}

# ============================================================
#  Process Execution Pool & Skip Detection
# ============================================================

$results = New-Object System.Collections.Generic.List[object]
$running = New-Object System.Collections.ArrayList
$queue   = [System.Collections.Queue]::Synchronized((New-Object System.Collections.Queue))

foreach ($j in $jobList) { [void]$queue.Enqueue($j) }

$done = 0
$sw = [System.Diagnostics.Stopwatch]::StartNew()

function Start-ScadJob {
    param($Job)
    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    if ($UseWine) {
        $psi.FileName                = $WineBin
        $psi.Arguments               = "`"$OpenScadPath`" $($Job.Cmd)"
        $psi.EnvironmentVariables['WINEDEBUG'] = '-all'
    } else {
        $psi.FileName                = $OpenScadPath
        $psi.Arguments               = $Job.Cmd
    }
    $psi.UseShellExecute         = $false
    $psi.CreateNoWindow          = $true
    $psi.RedirectStandardError   = $true
    $psi.RedirectStandardOutput  = $true

    $p = [System.Diagnostics.Process]::new()
    $p.StartInfo = $psi
    [void]$p.Start()

    [pscustomobject]@{
        Job     = $Job
        Proc    = $p
        ErrTask = $p.StandardError.ReadToEndAsync()
        OutTask = $p.StandardOutput.ReadToEndAsync()
        Watch   = [System.Diagnostics.Stopwatch]::StartNew()
    }
}

function Complete-ScadJob {
    param($Entry)
    $j = $Entry.Job
    $code = $Entry.Proc.ExitCode
    if ($null -eq $code) { $code = 0 }

    $size = if (Test-Path -LiteralPath $j.Out) { (Get-Item -LiteralPath $j.Out).Length } else { 0 }
    $minThresh = if ($j.IsPreview) { 500 } else { 300 }
    $status =
        if ($code -ne 0) { 'FAILED' }
        elseif ($size -lt $minThresh) { 'EMPTY' }
        else { 'OK' }

    if ($status -eq 'OK' -and $j.IsPreview -and $j.CropPreview) {
        $cropped = Invoke-AutoCropImage -ImagePath $j.Out -Padding $j.CropPadding
        if ($cropped -and (Test-Path -LiteralPath $j.Out)) {
            $size = (Get-Item -LiteralPath $j.Out).Length
        }
    }

    $fit = $null
    if (Test-Path -LiteralPath $j.Log) {
        $fit = Select-String -LiteralPath $j.Log -Pattern 'PACK\|[^"]*|FIT\|[^"]*' -AllMatches |
               ForEach-Object { $_.Matches.Value } | Select-Object -First 1
    }

    $colour = switch ($status) { 'OK' { 'Green' } 'EMPTY' { 'Yellow' } default { 'Red' } }
    Write-Host ("[{0,4}/{1}] {2,-7} {3,9:N0} B  {4} ({5:N1}s)" -f `
        $script:done, $script:total, $status, $size, $j.Name, $Entry.Watch.Elapsed.TotalSeconds) -ForegroundColor $colour

    if ($status -eq 'EMPTY') {
        Write-Host ("           -> No geometry. If this is a *_backing part, check that backing plaque parameters fit.") -ForegroundColor Yellow
    }
    if ($status -eq 'FAILED') {
        $wineNoise = '^[0-9a-f]{4,}:(err|fixme|warn):'
        $rawLines = @()
        if (Test-Path -LiteralPath $j.Log) {
            $rawLines = (Get-Content -LiteralPath $j.Log -ErrorAction SilentlyContinue) |
                ForEach-Object { $_.Trim() } |
                Where-Object { $_ -and ($_ -notmatch $wineNoise) }
        }
        $errLines = $rawLines | Where-Object { $_ -match '(ERROR:|Assertion|syntax error|failed:)' }
        $tail = if ($errLines) { $errLines | Select-Object -Last 4 } else { $rawLines | Select-Object -Last 4 }
        if (-not $tail) { $tail = @("Process exited with code $code") }
        foreach ($line in $tail) { Write-Host "           $line" -ForegroundColor Red }
    }

    $script:results.Add([pscustomobject]@{
        Name = $j.Name; Cartridge = $j.Cart; Pattern = $j.Pattern; Layout = $j.Layout
        Part = $j.Part; Rounds = $j.Rounds; Status = $status; ExitCode = $code
        Bytes = $size; Seconds = [math]::Round($Entry.Watch.Elapsed.TotalSeconds, 1)
        File = $j.Out; Fit = $fit
    })
}

while ($queue.Count -gt 0 -or $running.Count -gt 0) {
    while ($running.Count -lt $Jobs -and $queue.Count -gt 0) {
        $j = $queue.Dequeue()

        $alreadyDone = $false
        $skipReason = '(exists)'
        $size = 0

        if (Test-Path -LiteralPath $j.Out) {
            $size = (Get-Item -LiteralPath $j.Out).Length
            if (-not $isOverwrite) {
                $alreadyDone = $true
            }
        } elseif ((-not $isOverwrite) -and $doZip -and $j.ZipPath -and (Test-Path -LiteralPath $j.ZipPath)) {
            try {
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $zf = [System.IO.Compression.ZipFile]::OpenRead($j.ZipPath)
                try {
                    $targetEntry = if ($j.ArcnameInZip) { $j.ArcnameInZip.Replace('\', '/') } else { [IO.Path]::GetFileName($j.Out) }
                    $entry = $zf.GetEntry($targetEntry)
                    if ($null -ne $entry) {
                        $size = $entry.Length
                        $alreadyDone = $true
                        $skipReason = "(archived in $([IO.Path]::GetFileName($j.ZipPath)))"
                    }
                } finally {
                    $zf.Dispose()
                }
            } catch {}
        }

        if ($alreadyDone) {
            $done++
            Write-Host ("[{0,4}/{1}] SKIP    {2,9:N0} B  {3} {4}" -f `
                $done, $total, $size, $j.Name, $skipReason) -ForegroundColor DarkCyan
            $results.Add([pscustomobject]@{
                Name = $j.Name; Cartridge = $j.Cart; Pattern = $j.Pattern; Layout = $j.Layout
                Part = $j.Part; Rounds = $j.Rounds; Status = 'SKIPPED'; ExitCode = 0
                Bytes = $size; Seconds = 0
                File = $j.Out; Fit = $null
            })
            continue
        }

        [void]$running.Add((Start-ScadJob -Job $j))
    }

    Start-Sleep -Milliseconds 200

    for ($i = $running.Count - 1; $i -ge 0; $i--) {
        $entry = $running[$i]
        if ($entry.Proc.HasExited) {
            $entry.Proc.WaitForExit()
            $entry.Watch.Stop()
            $done++
            $logContent = @(
                "COMMAND: $(if ($UseWine) { "$WineBin $OpenScadPath" } else { $OpenScadPath }) $($entry.Job.Cmd)",
                "EXIT CODE: $($entry.Proc.ExitCode)",
                "",
                "--- STDERR / ECHO ---",
                $entry.ErrTask.Result,
                "",
                "--- STDOUT ---",
                $entry.OutTask.Result
            )
            Set-Content -LiteralPath $entry.Job.Log -Value $logContent -ErrorAction SilentlyContinue
            Complete-ScadJob -Entry $entry
            $entry.Proc.Dispose()
            $running.RemoveAt($i)
        }
    }

    if ($total -gt 0) {
        Write-Progress -Activity 'Exporting ammo box parts' `
                       -Status "$done of $total" `
                       -PercentComplete ([int](100 * $done / $total))
    }
}

$sw.Stop()
Write-Progress -Activity 'Exporting ammo box parts' -Completed

$nowIso = [System.DateTime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ")
$srcLabel = if ($Preset -and $Preset.Count -eq 1) { $Preset[0] } elseif ($Config) { [IO.Path]::GetFileName($Config) } else { "CLI" }

# Write package-local manifest.json for each package before archiving
foreach ($pkgKey in $packages.Keys) {
    $pkg = $packages[$pkgKey]
    $folderPath = $pkg.Folder
    if (-not (Test-Path -LiteralPath $folderPath)) { continue }

    $pkgFiles = @(Get-ChildItem -LiteralPath $folderPath -File | Where-Object { $_.Extension -notin @('.zip', '.png') -and $_.Name -ne 'manifest.json' } | ForEach-Object { $_.Name })
    $jsonObj = [ordered]@{
        name      = $pkg.ConfigStem
        type      = $pkg.Type
        timestamp = $nowIso
        source    = $srcLabel
        archive   = [IO.Path]::GetFileName($pkg.ZipPath)
        files     = $pkgFiles
    }
    try {
        $jsonStr = $jsonObj | ConvertTo-Json -Depth 4
        [System.IO.File]::WriteAllText((Join-Path $folderPath 'manifest.json'), $jsonStr, [System.Text.Encoding]::UTF8)
    } catch {
        Write-Warning "Could not write manifest.json in $folderPath: $_"
    }
}

if ($doZip) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Write-Host "`nCreating .zip packages for exported configurations..." -ForegroundColor Cyan

    foreach ($pkgKey in $packages.Keys) {
        $pkg = $packages[$pkgKey]
        $folderPath = $pkg.Folder
        $zipPath = $pkg.ZipPath

        if (-not (Test-Path -LiteralPath $folderPath)) { continue }

        $filesToZip = Get-ChildItem -LiteralPath $folderPath -Recurse -File |
            Where-Object { $_.Extension -notin @('.zip', '.png') }

        if (-not $filesToZip -or $filesToZip.Count -eq 0) { continue }

        $zipParent = Split-Path -Parent $zipPath
        if (-not (Test-Path -LiteralPath $zipParent)) {
            [void](New-Item -ItemType Directory -Force -Path $zipParent)
        }

        if (Test-Path -LiteralPath $zipPath) {
            Remove-Item -LiteralPath $zipPath -Force
        }

        $zf = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($file in $filesToZip) {
                $arcName = if ($pkg.Type -eq 'ideal') {
                    $file.FullName.Substring($folderPath.Length).TrimStart('\', '/').Replace('\', '/')
                } else {
                    $file.Name
                }
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $zf,
                    $file.FullName,
                    $arcName,
                    [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        } finally {
            $zf.Dispose()
        }

        $zipSize = (Get-Item -LiteralPath $zipPath).Length
        $relZip = $zipPath.Substring($root.Length).TrimStart('\', '/')
        Write-Host ("  ZIP {0,9:N0} B  {1}" -f $zipSize, $relZip) -ForegroundColor Green

        if ($doDeleteAfterZip) {
            try {
                $verifyZf = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
                $isValid = ($verifyZf.Entries.Count -gt 0)
                $verifyZf.Dispose()

                if ($isValid -and (Test-Path -LiteralPath $folderPath) -and ($folderPath -ne $root)) {
                    Remove-Item -LiteralPath $folderPath -Recurse -Force
                    $relFolder = $folderPath.Substring($root.Length).TrimStart('\', '/')
                    Write-Host ("  DEL Cleaned source folder: {0}" -f $relFolder) -ForegroundColor Cyan
                }
            } catch {
                Write-Warning "Could not verify or delete source folder '$folderPath': $_"
            }
        }
    }
}

# ============================================================
#  Summary & Upsert Manifest Generation
# ============================================================

$manifest = Join-Path $root 'manifest.csv'
$existingMap = [ordered]@{}

if (Test-Path -LiteralPath $manifest) {
    try {
        $imported = Import-Csv -LiteralPath $manifest -Encoding UTF8
        foreach ($row in $imported) {
            $k = if ($row.File) { $row.File } else { $row.Name }
            if ($k) { $existingMap[$k] = $row }
        }
    } catch {
        Write-Warning "Could not read existing manifest.csv: $_"
    }
}

if ($CleanManifest) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $pruned = [ordered]@{}
    foreach ($k in $existingMap.Keys) {
        $row = $existingMap[$k]
        $keep = $false
        if ($row.File -and (Test-Path -LiteralPath $row.File)) {
            $keep = $true
        } else {
            $fPath = [string]$row.File
            $fName = [IO.Path]::GetFileName($fPath)
            $curr = [IO.Path]::GetDirectoryName($fPath)
            while ($curr -and $curr.Length -ge $root.Length) {
                $zips = Get-ChildItem -LiteralPath $curr -Filter '*.zip' -File -ErrorAction SilentlyContinue
                foreach ($z in $zips) {
                    try {
                        $testZf = [System.IO.Compression.ZipFile]::OpenRead($z.FullName)
                        foreach ($entry in $testZf.Entries) {
                            if ($entry.Name -eq $fName) { $keep = $true; break }
                        }
                        $testZf.Dispose()
                    } catch {}
                    if ($keep) { break }
                }
                if ($keep) { break }
                $curr = [IO.Path]::GetDirectoryName($curr)
            }
        }
        if ($keep) { $pruned[$k] = $row }
    }
    $existingMap = $pruned
}

foreach ($r in $script:results) {
    $k = [string]$r.File
    $prevRec = if ($existingMap.Contains($k)) { $existingMap[$k] } else { $null }

    $recStatus = $r.Status
    if ($recStatus -eq 'SKIPPED' -and $prevRec -and $prevRec.Status -and $prevRec.Status -ne 'SKIPPED') {
        $recStatus = $prevRec.Status
    }
    $recTime = if ($r.Status -eq 'SKIPPED' -and $prevRec -and $prevRec.Timestamp) { $prevRec.Timestamp } else { $nowIso }
    $recSrc  = if ($r.Status -eq 'SKIPPED' -and $prevRec -and $prevRec.Source) { $prevRec.Source } else { $srcLabel }
    $fitVal  = if ($r.Fit) { $r.Fit } elseif ($prevRec -and $prevRec.Fit) { $prevRec.Fit } else { '' }
    $wtVal   = if ($prevRec -and $prevRec.Watertight) { $prevRec.Watertight } else { '' }
    $triVal  = if ($prevRec -and $prevRec.Triangles) { $prevRec.Triangles } else { '' }

    $existingMap[$k] = [pscustomobject]@{
        Name       = $r.Name
        Cartridge  = $r.Cartridge
        Pattern    = $r.Pattern
        Layout     = $r.Layout
        Part       = $r.Part
        Rounds     = $r.Rounds
        Status     = $recStatus
        ExitCode   = if ($r.Status -ne 'SKIPPED') { $r.ExitCode } elseif ($prevRec) { $prevRec.ExitCode } else { 0 }
        Bytes      = $r.Bytes
        Seconds    = if ($r.Status -ne 'SKIPPED') { $r.Seconds } elseif ($prevRec) { $prevRec.Seconds } else { 0 }
        File       = $r.File
        Fit        = $fitVal
        Watertight = $wtVal
        Triangles  = $triVal
        Timestamp  = $recTime
        Source     = $recSrc
    }
}

$sortedRows = $existingMap.Values | Sort-Object Cartridge, Pattern, Layout, Part, Name
$sortedRows | Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8

$ok      = @($results | Where-Object Status -eq 'OK').Count
$empty   = @($results | Where-Object Status -eq 'EMPTY')
$failed  = @($results | Where-Object Status -eq 'FAILED')
$skipped = @($results | Where-Object Status -eq 'SKIPPED').Count

Write-Host ''
Write-Host '════════════════════════════════════════════════════'
Write-Host ("  OK: {0}   Empty: {1}   Failed: {2}   Skipped: {3}   in {4:mm\:ss}" -f `
    $ok, $empty.Count, $failed.Count, $skipped, $sw.Elapsed)
Write-Host "  Manifest : $manifest"
Write-Host "  Logs     : $logDir"
Write-Host '════════════════════════════════════════════════════'

if ($empty.Count) {
    Write-Host "`nEmpty geometry:" -ForegroundColor Yellow
    $empty | ForEach-Object { Write-Host "  $($_.Name)" -ForegroundColor Yellow }
}
if ($failed.Count) {
    Write-Host "`nFailed:" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "  $($_.Name)   (see $logDir)" -ForegroundColor Red }
    exit 1
}
