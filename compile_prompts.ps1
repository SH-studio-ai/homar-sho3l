param(
    [Parameter(Mandatory=$true)][string]$Episode
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$epDir = Join-Path (Join-Path $root "videos") $Episode
if (-not (Test-Path $epDir)) { throw "Episode directory not found: $epDir" }

$charsData = Get-Content (Join-Path $root "generic\characters.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$camData   = Get-Content (Join-Path $root "generic\camera_presets.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$epData    = Get-Content (Join-Path $epDir "episode.json") -Raw -Encoding UTF8 | ConvertFrom-Json

$charMap = @{}
foreach ($c in $charsData.characters) { $charMap[$c.id] = $c }

$assetMap = @{}
if ($epData.episode_assets) {
    foreach ($a in $epData.episode_assets) { $assetMap[$a.id] = $a }
}

$outBuildDir = Join-Path $epDir "build"
New-Item -ItemType Directory -Force -Path $outBuildDir | Out-Null
$outMdPath = Join-Path $outBuildDir "compiled_prompts.md"

$sb = New-Object System.Text.StringBuilder
$bt = [char]96
[void]$sb.AppendLine("# Compiled AI Prompts — $($epData.episode_id) ($($epData.title_ar))")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("- **Aspect Ratio:** ${bt}$($epData.format.aspect_ratio)${bt} (${bt}$($epData.format.resolution)${bt} @ ${bt}$($epData.format.fps)fps${bt})")
[void]$sb.AppendLine("- **Master Style:** ${bt}$($charsData.style_prompt)${bt}")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("---")
[void]$sb.AppendLine("")

foreach ($sc in $epData.scenes) {
    [void]$sb.AppendLine("## Scene $($sc.scene_number): $($sc.title_ar) ($($sc.duration_sec)s)")
    [void]$sb.AppendLine("")

    # Gather character reference files and visual descriptions
    $refFiles = New-Object System.Collections.Generic.List[string]
    $charSnippets = New-Object System.Collections.Generic.List[string]

    $hasSketch = $false
    if ($sc.sketch) {
        $sketchFull = Join-Path $epDir $sc.sketch
        if (Test-Path $sketchFull) {
            $hasSketch = $true
            $refFiles.Add("videos/$Episode/$($sc.sketch)  *(LAYOUT / COMPOSITION SKETCH ONLY)*")
        } else {
            $refFiles.Add("videos/$Episode/$($sc.sketch)  *(optional sketch — not drawn yet)*")
        }
    }

    foreach ($cid in $sc.characters) {
        if ($charMap.ContainsKey($cid)) {
            $cObj = $charMap[$cid]
            $refFiles.Add($cObj.reference_images[0])
            $charSnippets.Add("$($cObj.id): $($cObj.prompt_snippet)")
        }
    }
    if ($sc.episode_assets) {
        foreach ($aid in $sc.episode_assets) {
            if ($assetMap.ContainsKey($aid)) {
                $aObj = $assetMap[$aid]
                $refFiles.Add("videos/$Episode/$($aObj.path)")
                $charSnippets.Add("$($aObj.id): $($aObj.description)")
            }
        }
    }

    # Resolve camera preset
    $camText = ""
    if ($sc.camera_preset -and $camData.presets.PSObject.Properties[$sc.camera_preset]) {
        $presetObj = $camData.presets.($sc.camera_preset)
        $camText = $presetObj.prompt
        [void]$sb.AppendLine("- **Camera Preset:** ``$($sc.camera_preset)`` ($($presetObj.symbol) — $($presetObj.name_ar))")
    }
    if ($sc.camera_notes) {
        $camText = if ($camText) { "$camText $($sc.camera_notes)" } else { $sc.camera_notes }
    } elseif ($sc.camera_move) {
        $camText = if ($camText) { "$camText $($sc.camera_move)" } else { $sc.camera_move }
    }

    [void]$sb.AppendLine("- **Attach Reference Images:**")
    foreach ($rf in $refFiles) { [void]$sb.AppendLine("  - ``$rf``") }
    [void]$sb.AppendLine("")

    # Step 1: Sketch/Ref -> Finished Keyframe Prompt
    $sketchRule = if ($hasSketch) {
        "Use the first attached image (rough scratch sketch) ONLY for spatial layout, framing, and character positions — completely replace all rough stick figures, boxes, labels, and camera arrows with the finished hand-drawn crayon characters from the remaining reference images. Remove all sketch arrows and labels. "
    } else {
        ""
    }
    $topReserve = if ($sc.reserve_top_white_for_arabic) {
        "IMPORTANT: Leave the top 22% of the frame completely empty pure solid white (#FFFFFF) with NO text or timers drawn there (Arabic overlay will be added in post-production). "
    } else {
        ""
    }
    $charBlock = ($charSnippets -join "; ")
    $imgPrompt = "$($charsData.style_prompt) Aspect ratio $($epData.format.aspect_ratio). ${sketchRule}${topReserve}Characters & elements: $charBlock. Scene: $($sc.prompt) No written text or speech bubbles."

    [void]$sb.AppendLine("### Step 1: Image Keyframe Prompt (${bt}$($sc.keyframe_start)${bt})")
    [void]$sb.AppendLine('```text')
    [void]$sb.AppendLine($imgPrompt)
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine("")

    # Step 2: Keyframe -> Video AI Motion Prompt
    $frameRule = if ($sc.keyframe_end) {
        "Use videos/$Episode/$($sc.keyframe_start) as the starting frame and videos/$Episode/$($sc.keyframe_end) as the final frame. "
    } else {
        "Use videos/$Episode/$($sc.keyframe_start) as the starting frame. "
    }
    $sfxBlock = if ($sc.sfx -and $sc.sfx.Count -gt 0) { "Sound design: $($sc.sfx -join ', ')." } else { "" }
    $vidPrompt = "$frameRule$($charsData.style_prompt) Single unbroken $($sc.duration_sec)-second animated shot. Camera: $camText Action: $($sc.prompt) $topReserve$sfxBlock No written Arabic text or speech bubbles."

    [void]$sb.AppendLine("### Step 2: Video Generation Prompt (${bt}$($sc.duration_sec)s${bt} — Kling / Veo / Omni Flash / Runway)")
    [void]$sb.AppendLine('```text')
    [void]$sb.AppendLine($vidPrompt)
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("---")
    [void]$sb.AppendLine("")
}

[IO.File]::WriteAllText($outMdPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Compiled prompts written to: $outMdPath"
