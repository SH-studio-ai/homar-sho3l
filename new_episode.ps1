param(
    [Parameter(Mandatory=$true)][string]$Slug,
    [string]$TitleAr = "حلقة جديدة",
    [ValidateSet("9:16","16:9")][string]$AspectRatio = "9:16"
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$videosDir = Join-Path $root "videos"
$tplDir = Join-Path $videosDir "_template"

# Auto-detect next 3-digit episode number
$existingNums = Get-ChildItem $videosDir -Directory | Where-Object { $_.Name -match '^(\d{3})_' } | ForEach-Object { [int]$Matches[1] }
$nextNum = if ($existingNums) { ($existingNums | Measure-Object -Maximum).Maximum + 1 } else { 1 }
$numStr = "{0:D3}" -f $nextNum
$cleanSlug = ($Slug.ToLower() -replace '[^a-z0-9_]+', '_').Trim('_')
$epId = "${numStr}_${cleanSlug}"
$dest = Join-Path $videosDir $epId

if (Test-Path $dest) { throw "Episode folder already exists: $dest" }
Copy-Item -Path $tplDir -Destination $dest -Recurse -Force

$res = if ($AspectRatio -eq "9:16") { "1080x1920" } else { "1920x1080" }
$sbPath = Join-Path $dest "STORYBOARD.md"
$jsPath = Join-Path $dest "episode.json"

$sb = Get-Content $sbPath -Raw -Encoding UTF8
$sb = $sb.Replace("<NNN>", $numStr).Replace("<NNN_episode_slug>", $epId).Replace("<عنوان الحلقة بالعربي>", $TitleAr)
[IO.File]::WriteAllText($sbPath, $sb, (New-Object System.Text.UTF8Encoding($false)))

$js = Get-Content $jsPath -Raw -Encoding UTF8
$js = $js.Replace("NNN_episode_slug", $epId).Replace("عنوان الحلقة بالعربي", $TitleAr).Replace('"9:16"', "`"$AspectRatio`"").Replace('"1080x1920"', "`"$res`"")
[IO.File]::WriteAllText($jsPath, $js, (New-Object System.Text.UTF8Encoding($false)))

Write-Output "Created new episode workspace: $dest"
Write-Output "1) Edit $epId\STORYBOARD.md and $epId\episode.json"
Write-Output "2) Reference shared cast from generic\characters\ and style from generic\STYLE_BIBLE.md"
