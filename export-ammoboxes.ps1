<#
.SYNOPSIS
    Batch-exports every printable part of ammo_box.scad across a set of
    cartridges, row x column arrangements, and packing patterns.

.DESCRIPTION
    For each (cartridge x arrangement x pattern) combination the script emits
    thirteen printable STLs by default:

      box_no_backing        box body without plaque cavity
      box_with_backing      box body with plaque cavity (text_backing_box = true)
      box_labels            side text & caliber embossing positives
      box_backing           side plaque positive insert (text_backing_box = true)
      lid_pip               lid with captive print-in-place latches
      lid_no_backing        lid body without plaque cavity
      lid_with_backing      lid body with plaque cavity (text_backing_lid = true)
      lid_labels            lid top text positive
      lid_backing           lid plaque positive insert (text_backing_lid = true)
      latches_plated        locking latches arranged flat for standalone printing
      latches_multimaterial locking latches in lid position for multimaterial printing
      stacking_lip          interlocking rim insert
      lapping_cartridge     cartridge-shaped sanding / bore honing tool

.PARAMETER ShellType
    One or more cartridge names, matching name[0] in cartridge_db.scad
    exactly. Quote anything containing spaces or an ampersand.

.PARAMETER Arrangement
    One or more ROWSxCOLS strings, e.g. 10x10, 8x12. ROWS maps to box_rows
    (pockets along Y), COLS to box_columns (pockets along X). Accepts x, X
    or * as the separator.

.PARAMETER Preset
    One or more preset names from ammo_box.json to export. When passed,
    -ShellType and -Arrangement are optional.

.PARAMETER PresetFile
    Path to the JSON presets library file. Defaults to .\ammo_box.json.

.PARAMETER Pattern
    hex, square, or both. Defaults to both.

.EXAMPLE
    .\export-ammoboxes.ps1 -ShellType "9x19mm" -Arrangement 10x10

.EXAMPLE
    .\export-ammoboxes.ps1 -ShellType "9x19mm",".45 ACP" -Arrangement 8x10,10x12,12x12 -Jobs 6

.EXAMPLE
    .\export-ammoboxes.ps1 -Preset "9mm Luger 50rd Hex (.50 Cal M2A1)"

.EXAMPLE
    .\export-ammoboxes.ps1 -ShellType "5.56x45mm" -Arrangement 6x10 -Pattern hex -Define @{ percent_cartridge_exposed = 40 } -Strict
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [Alias('Cartridge')]
    [string[]] $ShellType,

    [Parameter(Position = 1)]
    [Alias('Layout', 'RowsByCols')]
    [string[]] $Arrangement,

    [Alias('p')]
    [string[]] $Preset,

    [string] $PresetFile = '.\ammo_box.json',

    [ValidateSet('hex', 'square', 'both')]
    [string] $Pattern = 'both',

    [string] $ScadFile = '.\ammo_box.scad',

    [string] $OutputDir = '.\stl',

    [string] $OpenScadPath = 'C:\Program Files\OpenSCAD (Nightly)\openscad.exe',

    [ValidateSet('stl', 'binstl', 'asciistl', '3mf', 'off', 'amf')]
    [string] $Format = 'binstl',

    # auto probes --help; the others force a choice when the probe misreads
    [ValidateSet('auto', 'backend', 'enable', 'none')]
    [string] $Backend = 'auto',

    [ValidateRange(1, 64)]
    [int] $Jobs = 4,

    # Extra -D pairs applied to every render, e.g. @{ layer_height = 0.25 }
    [hashtable] $Define = @{},

    # Only emit these part keys. Default: standard printable parts
    [ValidateSet('lid_pip','lid_with_backing','lid_no_backing','lid_labels','lid_backing',
                 'latches_multimaterial','latches_plated',
                 'box_with_backing','box_no_backing','box_labels','box_backing',
                 'stacking_lip','tri_can_preview','lapping_cartridge',
                 'box','box_backed','lid','lid_backed','lid_only','lid_only_backed',
                 'latches_only','latches_in_lid_position','lip','plated_main','plated_all')]
    [string[]] $Only,

    # strict_checks = true: every advisory warning becomes a hard error
    [switch] $Strict,

    # Also pass --hardwarnings, so OpenSCAD's own warnings abort the render
    [switch] $HardWarnings,

    # Re-export files that already exist
    [switch] $Force,

    # Print the command lines and exit without rendering
    [switch] $DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ============================================================
#  Helpers
# ============================================================

# Windows CommandLineToArgvW quoting. Wrap the token, escape embedded
# quotes as \" , and double any backslash run that butts against a quote.
# Doing this by hand and handing the launcher ONE pre-escaped string
# sidesteps the difference between PS 5.1 legacy argument passing and
# 7.3+ Standard.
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

# Render a PowerShell value as an OpenSCAD literal.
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
    return ($s -replace '_+', '_').Trim('_')
}

# ============================================================
#  Validate environment
# ============================================================

if ([string]::IsNullOrWhiteSpace($OpenScadPath) -or -not (Test-Path -LiteralPath $OpenScadPath)) {
    $candidates = @(
        'C:\Program Files\OpenSCAD (Nightly)\openscad.exe',
        'C:\Program Files\OpenSCAD (Nightly)\openscad.com',
        'C:\Program Files\OpenSCAD\openscad.exe',
        'C:\Program Files\OpenSCAD\openscad.com',
        '/opt/openscad-nightly/openscad.exe',
        '/opt/openscad-nightly/openscad.com'
    )
    $found = $null
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) { $found = $c; break }
    }
    if ($found) {
        $OpenScadPath = $found
    } elseif (-not (Test-Path -LiteralPath $OpenScadPath)) {
        throw "OpenSCAD not found at '$OpenScadPath'. Pass -OpenScadPath to override."
    }
}
$scad = (Resolve-Path -LiteralPath $ScadFile).Path
$scadDir = Split-Path -Parent $scad

foreach ($dep in 'cartridge_db.scad', 'qr.scad', 'honeycomb.scad') {
    if (-not (Test-Path -LiteralPath (Join-Path $scadDir $dep))) {
        Write-Warning "'$dep' is not beside $([IO.Path]::GetFileName($scad)) - OpenSCAD resolves include/use relative to the .scad file and will fail."
    }
}

# Auto-detect Wine if running a Windows .exe / .com on Linux
$UseWine = $false
$WineBin = $null
$isWin = ($PSVersionTable.PSEdition -ne 'Core') -or $IsWindows
if (-not $isWin -and ($OpenScadPath -match '\.(exe|com)$')) {
    $wineCandidates = @(
        '/opt/wine-stable/bin/wine',
        '/usr/bin/wine',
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

# ── Which manifold switch does this build understand? ────────────
# OpenSCAD writes its usage banner to STDERR, and PowerShell turns
# stderr from a native command into ErrorRecords. Under
# $ErrorActionPreference = 'Stop' the first one is fatal, so the probe
# must not route stderr through the error stream at all. Start-Process
# with file redirection bypasses it completely.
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
            Write-Warning ('Could not detect a manifold switch in --help. ' +
                'Renders will use the default engine. Force it with ' +
                '-Backend backend  (2023.06 and newer)  or  -Backend enable  (older nightlies).')
        }
    }
}

Write-Host "OpenSCAD : $(if ($UseWine) { "$WineBin $OpenScadPath" } else { $OpenScadPath })"
Write-Host "Backend  : $(if ($backendArgs) { $backendArgs[0] } else { 'default (CGAL)' })"

# -o infers the format from the file extension, so binstl/asciistl -- which
# are --export-format tokens, not extensions -- both have to land on .stl
$ext = switch ($Format) { 'binstl' { 'stl' } 'asciistl' { 'stl' } default { $Format } }

# ============================================================
#  Part table
#  Backing renders MUST enable their text_backing_* flag or
#  text_backing_solid() is skipped and the STL comes out empty.
# ============================================================

$allParts = @(
    # Intuitive nomenclature (Item 1.a)
    [pscustomobject]@{ Key='lid_pip';                 Render='lid_pip';                 BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lid_with_backing';        Render='lid_with_backing';        BoxBack=$false; LidBack=$true  }
    [pscustomobject]@{ Key='lid_no_backing';          Render='lid_no_backing';          BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lid_labels';              Render='lid_labels';              BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lid_backing';             Render='lid_backing';             BoxBack=$false; LidBack=$true  }
    [pscustomobject]@{ Key='latches_multimaterial';   Render='latches_multimaterial';   BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='latches_plated';          Render='latches_plated';          BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='box_with_backing';        Render='box_with_backing';        BoxBack=$true;  LidBack=$false }
    [pscustomobject]@{ Key='box_no_backing';          Render='box_no_backing';          BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='box_labels';              Render='box_labels';              BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='box_backing';             Render='box_backing';             BoxBack=$true;  LidBack=$false }
    [pscustomobject]@{ Key='stacking_lip';            Render='stacking_lip';            BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='tri_can_preview';         Render='tri_can_preview';         BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lapping_cartridge';       Render='lapping_cartridge';       BoxBack=$false; LidBack=$false }

    # Legacy aliases (fully preserved for workflow compatibility)
    [pscustomobject]@{ Key='box';                     Render='box';                     BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='box_backed';              Render='box_backed';              BoxBack=$true;  LidBack=$false }
    [pscustomobject]@{ Key='lid';                     Render='lid';                     BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lid_backed';              Render='lid_backed';              BoxBack=$false; LidBack=$true  }
    [pscustomobject]@{ Key='lid_only';                Render='lid_only';                BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lid_only_backed';         Render='lid_only_backed';         BoxBack=$false; LidBack=$true  }
    [pscustomobject]@{ Key='latches_only';            Render='latches_only';            BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='latches_in_lid_position'; Render='latches_in_lid_position'; BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='lip';                     Render='lip';                     BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='plated_main';             Render='plated_main';             BoxBack=$false; LidBack=$false }
    [pscustomobject]@{ Key='plated_all';              Render='plated_all';              BoxBack=$false; LidBack=$false }
)

$defaultPartKeys = @(
    'box_no_backing', 'box_with_backing', 'box_labels', 'box_backing',
    'lid_pip', 'lid_no_backing', 'lid_with_backing', 'lid_labels', 'lid_backing',
    'latches_plated', 'latches_multimaterial', 'stacking_lip', 'lapping_cartridge'
)

$partTable = if ($Only) {
    @($allParts | Where-Object { $Only -contains $_.Key })
} else {
    @($allParts | Where-Object { $defaultPartKeys -contains $_.Key })
}

# ============================================================
#  Resolve targets (Presets or Cartridge x Arrangement)
# ============================================================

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

        $tierPattern = [regex]'Tier\s+(\d+)\s*\([^)]*\):\s*(\d+)x(\d+)\s+pockets\s*=\s*(\d+)\s+rds/box'
        $matches = $tierPattern.Matches($content)
        if ($matches.Count -eq 0) { return $null }

        $tierLevels = [ordered]@{}
        $tierInfo   = [ordered]@{}
        foreach ($m in $matches) {
            $k = [int]$m.Groups[1].Value
            $c = [int]$m.Groups[2].Value
            $r = [int]$m.Groups[3].Value
            $rds = [int]$m.Groups[4].Value
            $key = "{0}_{1}" -f $c, $r
            if (-not $tierLevels.Contains($key)) {
                $tierLevels[$key] = New-Object System.Collections.Generic.List[int]
                $tierInfo[$key] = [pscustomobject]@{
                    TierIdx = $k
                    Cols    = $c
                    Rows    = $r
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
                Cols     = $info.Cols
                Rows     = $info.Rows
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

$targets = New-Object System.Collections.Generic.List[object]

if ($Preset -and $Preset.Count -gt 0) {
    if (-not (Test-Path -LiteralPath $PresetFile)) {
        throw "Preset file '$PresetFile' not found."
    }
    $presetRaw = Get-Content -LiteralPath $PresetFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $presetMap = $presetRaw.parameterSets

    foreach ($pname in $Preset) {
        if (-not $presetMap.PSObject.Properties[$pname]) {
            Write-Warning "Preset '$pname' not found in $PresetFile, skipping."
            continue
        }
        $psetObj = $presetMap.$pname
        $cart = if ($psetObj.selected_cartridge_name) { [string]$psetObj.selected_cartridge_name } else { '9x19mm' }
        $pat  = if ($psetObj.packing_pattern) { [string]$psetObj.packing_pattern } else { 'hex' }
        $r    = if ($psetObj.box_rows) { [int]$psetObj.box_rows } else { 10 }
        $c    = if ($psetObj.box_columns) { [int]$psetObj.box_columns } else { 10 }

        $pDefs = @{}
        foreach ($prop in $psetObj.PSObject.Properties) {
            $pDefs[$prop.Name] = $prop.Value
        }

        if (Test-IdealPack $psetObj $Define) {
            $uniqueTiers = Get-IdealTiers -PName $pname -PDefs $pDefs -ExtraDefs $Define
            if ($uniqueTiers -and $uniqueTiers.Count -gt 0) {
                Write-Host ("Preset '{0}' has ideal fill enabled: discovered {1} unique tier(s):" -f $pname, $uniqueTiers.Count) -ForegroundColor Cyan
                foreach ($ut in $uniqueTiers) {
                    Write-Host ("  -> {0} (Tier {1}): {2}x{3} pockets ({3}rx{2}c, {4} rds/box)" -f $ut.LayerStr, $ut.TierIdx, $ut.Cols, $ut.Rows, $ut.Rounds) -ForegroundColor Cyan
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
        })
    }
} elseif ($ShellType -and $Arrangement) {
    $layouts = @(
        foreach ($a in $Arrangement) {
            if ($a -notmatch '^\s*(\d+)\s*[xX*]\s*(\d+)\s*$') {
                throw "Arrangement '$a' is not ROWSxCOLS, e.g. 10x12."
            }
            $r = [int]$Matches[1]; $c = [int]$Matches[2]
            if ($r -lt 1 -or $r -gt 40 -or $c -lt 1 -or $c -gt 40) {
                throw "Arrangement '$a' is outside the 1-40 range ammo_box.scad allows for box_rows / box_columns."
            }
            [pscustomobject]@{ Rows = $r; Cols = $c; Tag = "{0}rx{1}c" -f $r, $c }
        }
    )
    $patterns = if ($Pattern -eq 'both') { @('hex', 'square') } else { @($Pattern) }

    foreach ($cart in $ShellType) {
        foreach ($pat in $patterns) {
            foreach ($lay in $layouts) {
                if (Test-IdealPack $null $Define) {
                    $baseD = @{
                        selected_cartridge_name = $cart
                        packing_pattern         = $pat
                        box_rows                = $lay.Rows
                        box_columns             = $lay.Cols
                    }
                    $uniqueTiers = Get-IdealTiers -PName $null -PDefs $null -ExtraDefs $Define -BaseDefs $baseD
                    if ($uniqueTiers -and $uniqueTiers.Count -gt 0) {
                        Write-Host ("Ideal fill enabled for {0} {1} {2}: discovered {3} unique tier(s):" -f $cart, $pat, $lay.Tag, $uniqueTiers.Count) -ForegroundColor Cyan
                        foreach ($ut in $uniqueTiers) {
                            Write-Host ("  -> {0} (Tier {1}): {2}x{3} pockets ({3}rx{2}c, {4} rds/box)" -f $ut.LayerStr, $ut.TierIdx, $ut.Cols, $ut.Rows, $ut.Rounds) -ForegroundColor Cyan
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
                })
            }
        }
    }
} else {
    throw "Must provide either -ShellType and -Arrangement, or -Preset."
}

if ($targets.Count -eq 0) {
    throw "No valid export targets resolved."
}

# ============================================================
#  Build the job list
# ============================================================

$root = (New-Item -ItemType Directory -Force -Path $OutputDir).FullName
$logDir = (New-Item -ItemType Directory -Force -Path (Join-Path $root '_logs')).FullName

$jobList = New-Object System.Collections.Generic.List[object]

foreach ($tgt in $targets) {
    $cartSafe = Get-SafeName $tgt.Cartridge
    $isIdeal = [bool]($tgt.PSObject.Properties['IsIdeal'] -and $tgt.IsIdeal)

    if ($isIdeal) {
        $packSlug = if ($tgt.PresetName) { Get-SafeName $tgt.PresetName } else { "{0}_{1}rx{2}c" -f $tgt.Pattern, $tgt.BaseRows, $tgt.BaseCols }
        $packFolder = if ($packSlug.ToLower().StartsWith('ideal_')) { $packSlug } else { "ideal_pack_$packSlug" }
        $layerSub = "{0}_{1}" -f $tgt.LayerStr, $tgt.Tag
        $stem = '{0}_{1}_{2}_{3}' -f $cartSafe, $tgt.Pattern, $tgt.LayerStr, $tgt.Tag
        $outSub = New-Item -ItemType Directory -Force -Path (Join-Path $root (Join-Path $cartSafe (Join-Path $packFolder $layerSub)))
    } else {
        $stem = '{0}_{1}_{2}' -f $cartSafe, $tgt.Pattern, $tgt.Tag
        $outSub = New-Item -ItemType Directory -Force -Path (Join-Path $root (Join-Path $cartSafe "$($tgt.Pattern)_$($tgt.Tag)"))
    }

    foreach ($p in $partTable) {
        $outFile = Join-Path $outSub.FullName ('{0}_{1}.{2}' -f $stem, $p.Key, $ext)

        $defs = [ordered]@{}
        if ($tgt.PresetDefs) {
            foreach ($k in $tgt.PresetDefs.Keys) {
                $defs[$k] = $tgt.PresetDefs[$k]
            }
        }
        $defs['render_part']             = $p.Render
        $defs['selected_cartridge_name'] = $tgt.Cartridge
        $defs['packing_pattern']         = $tgt.Pattern
        $defs['box_rows']                = if ($tgt.PSObject.Properties['BaseRows']) { $tgt.BaseRows } else { $tgt.Rows }
        $defs['box_columns']             = if ($tgt.PSObject.Properties['BaseCols']) { $tgt.BaseCols } else { $tgt.Cols }
        $defs['text_backing_box']        = $p.BoxBack
        $defs['text_backing_lid']        = $p.LidBack
        $defs['strict_checks']           = [bool]$Strict
        if ($tgt.PSObject.Properties['IdealFillTier']) {
            $defs['ideal_fill_tier']     = $tgt.IdealFillTier
        }

        foreach ($k in $Define.Keys) {
            $defs[$k] = $Define[$k]
        }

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

        $entry = [pscustomobject]@{
            Name    = '{0}_{1}' -f $stem, $p.Key
            Cart    = $tgt.Cartridge
            Pattern = $tgt.Pattern
            Layout  = if ($isIdeal) { "{0}_{1}" -f $tgt.LayerStr, $tgt.Tag } else { $tgt.Tag }
            Part    = $p.Key
            Rounds  = $tgt.Rows * $tgt.Cols
            Out     = $outFile
            Log     = Join-Path $logDir ('{0}_{1}.log' -f $stem, $p.Key)
            Cmd     = (($tokens | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
        }
        $jobList.Add($entry)
    }
}

$total = $jobList.Count
Write-Host ("Planned  : {0} exports across {1} target configuration(s) and {2} part(s)" -f `
    $total, $targets.Count, $partTable.Count)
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
#  Run, with a simple throttled process pool
# ============================================================

$results = New-Object System.Collections.Generic.List[object]
$running = New-Object System.Collections.ArrayList
$queue   = [System.Collections.Queue]::Synchronized((New-Object System.Collections.Queue))
foreach ($j in $jobList) { [void]$queue.Enqueue($j) }

$done = 0
$sw = [System.Diagnostics.Stopwatch]::StartNew()

# Launch one OpenSCAD render as a raw System.Diagnostics.Process.
# Start-Process -NoNewWindow -PassThru drops the process handle, which
# makes ExitCode come back $null on every job (PowerShell issue #5421),
# so the pool could never tell success from failure -- every render was
# reported FAILED even though the STL was written. A raw Process keeps
# the handle and ExitCode works.
#
# stderr/stdout are drained with async reads into Tasks; OpenSCAD's
# echo() output is large and would otherwise deadlock the child once
# the OS pipe buffer fills.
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

    # Belt and braces: if a future PowerShell build ever hands back a null
    # ExitCode again, treat it as success and let the file size decide.
    $code = $Entry.Proc.ExitCode
    if ($null -eq $code) { $code = 0 }

    $size = if (Test-Path -LiteralPath $j.Out) { (Get-Item -LiteralPath $j.Out).Length } else { 0 }

    # OpenSCAD happily writes a valid-but-empty mesh. Anything under a few
    # hundred bytes has no triangles worth printing.
    $status =
        if ($code -ne 0) { 'FAILED' }
        elseif ($size -lt 300) { 'EMPTY' }
        else { 'OK' }

    $fit = $null
    if (Test-Path -LiteralPath $j.Log) {
        $fit = Select-String -LiteralPath $j.Log -Pattern 'PACK\|[^"]*|FIT\|[^"]*' -AllMatches |
               ForEach-Object { $_.Matches.Value } | Select-Object -First 1
    }

    $colour = switch ($status) { 'OK' { 'DarkGray' } 'EMPTY' { 'Yellow' } default { 'Red' } }
    Write-Host ("[{0,4}/{1}] {2,-7} {3,9:N0} B  {4}" -f `
        $script:done, $script:total, $status, $size, $j.Name) -ForegroundColor $colour

    if ($status -eq 'EMPTY') {
        Write-Host ("           -> no geometry. If this is a *_backing part, check that the plaque " +
                    "fits: _tb_t() clamps to (wall - text_backing_inset - 0.4).") -ForegroundColor Yellow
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

        if ((Test-Path -LiteralPath $j.Out) -and -not $Force) {
            $done++
            Write-Host ("[{0,4}/{1}] SKIP    (exists)   {2}" -f $done, $total, $j.Name) -ForegroundColor DarkCyan
            $results.Add([pscustomobject]@{
                Name = $j.Name; Cartridge = $j.Cart; Pattern = $j.Pattern; Layout = $j.Layout
                Part = $j.Part; Rounds = $j.Rounds; Status = 'SKIPPED'; ExitCode = 0
                Bytes = (Get-Item -LiteralPath $j.Out).Length; Seconds = 0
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
            # WaitForExit() reaps the child, guarantees ExitCode is final, and
            # waits for the async pipe readers to finish so .Result can't block.
            $entry.Proc.WaitForExit()
            $entry.Watch.Stop()
            $done++
            # Flush drained streams to the log file combining stdout and stderr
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

# ============================================================
#  Summary
# ============================================================

$manifest = Join-Path $root 'manifest.csv'
$results | Sort-Object Cartridge, Pattern, Layout, Part |
    Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8

$ok      = @($results | Where-Object Status -eq 'OK').Count
$empty   = @($results | Where-Object Status -eq 'EMPTY')
$failed  = @($results | Where-Object Status -eq 'FAILED')
$skipped = @($results | Where-Object Status -eq 'SKIPPED').Count

Write-Host ''
Write-Host '════════════════════════════════════════════════════'
Write-Host ("  OK {0}   empty {1}   failed {2}   skipped {3}   in {4:mm\:ss}" -f `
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
