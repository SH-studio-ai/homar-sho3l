param(
    [Parameter(Mandatory=$true)][string]$ClipName,
    [Parameter(Mandatory=$true)][string]$PayloadPath,
    [Parameter(Mandatory=$true)][string]$OutMp4
)
$ErrorActionPreference = "Stop"
$key = [Environment]::GetEnvironmentVariable("GEMINI_API_KEY", "User")
if (-not $key) { throw "GEMINI_API_KEY not found in User environment" }

$epDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$respFile = Join-Path $epDir "build\omni\resp_$ClipName.json"
Write-Output "[$ClipName] Calling Gemini Omni 1.2 Flash Interactions API..."

$httpCode = curl.exe -sS -m 900 -X POST `
    -H "x-goog-api-key: $key" `
    -H "Content-Type: application/json" `
    --data-binary "@$PayloadPath" `
    -o $respFile `
    -w "%{http_code}" `
    "https://generativelanguage.googleapis.com/v1beta/interactions"

Write-Output "[$ClipName] HTTP status: $httpCode"
if ($httpCode -ne "200") {
    $errPreview = (Get-Content $respFile -Raw -ErrorAction SilentlyContinue)
    if ($errPreview.Length -gt 800) { $errPreview = $errPreview.Substring(0, 800) }
    throw "[$ClipName] API error HTTP $httpCode : $errPreview"
}

$json = Get-Content $respFile -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Output "[$ClipName] Interaction ID: $($json.id) | Status: $($json.status)"

# Find video output block in steps[]
$videoBlock = $null
foreach ($step in $json.steps) {
    if ($step.type -eq "model_output" -and $step.content) {
        foreach ($c in $step.content) {
            if ($c.type -eq "video") { $videoBlock = $c }
        }
    }
}
if (-not $videoBlock) {
    throw "[$ClipName] No video content found in response steps. Check $respFile"
}

if ($videoBlock.uri) {
    $rawUri = $videoBlock.uri
    $fileId = ($rawUri -replace '.*files/', '') -replace '[:?].*', ''
    Write-Output "[$ClipName] Downloading video file files/$fileId ..."
    $dlUrl1 = "https://generativelanguage.googleapis.com/v1beta/files/${fileId}:download?alt=media"
    $dlCode = curl.exe -sS -L -m 300 -H "x-goog-api-key: $key" -o $OutMp4 -w "%{http_code}" $dlUrl1
    if ($dlCode -ne "200" -or (Get-Item $OutMp4).Length -lt 10000) {
        Write-Output "[$ClipName] Primary download returned $dlCode, trying direct URI..."
        $dlUrl2 = if ($rawUri -match '\?') { "$rawUri&alt=media" } else { "$rawUri?alt=media" }
        $dlCode = curl.exe -sS -L -m 300 -H "x-goog-api-key: $key" -o $OutMp4 -w "%{http_code}" $dlUrl2
    }
    if ($dlCode -ne "200") { throw "[$ClipName] Download failed with HTTP $dlCode" }
} elseif ($videoBlock.data) {
    Write-Output "[$ClipName] Decoding inline base64 video..."
    [IO.File]::WriteAllBytes($OutMp4, [Convert]::FromBase64String($videoBlock.data))
} else {
    throw "[$ClipName] Video block has neither uri nor data"
}

$sizeMB = [math]::Round((Get-Item $OutMp4).Length / 1MB, 2)
Write-Output "[$ClipName] SAVED SUCCESSFULLY: $OutMp4 ($sizeMB MB)"
