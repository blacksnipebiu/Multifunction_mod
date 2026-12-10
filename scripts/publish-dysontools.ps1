<#
.SYNOPSIS
    把 Multifunction_mod 的发布包上传到 DysonTools 自建模组站（POST {Url}/File/AdminUploadFile）。

.DESCRIPTION
    和服务端管理页「文件上传」走同一个接口：multipart（file / type=Mod / modInfo），
    modInfo 取自包内 manifest.json，凭据放在 X-Admin-Token 头里。

    地址与凭据优先用参数，其次读环境变量 DYSONTOOLS_URL / DYSONTOOLS_TOKEN：

        $env:DYSONTOOLS_URL = "https://your-host/dyson"   # 站点根地址，含 PathBase
        $env:DYSONTOOLS_TOKEN = "<AdminToken>"
        .\scripts\publish-dysontools.ps1 -Version 4.0.10

    服务端按 md5 去重：同 md5 + 同文件名会返回「文件已存在」，脚本按已发布处理（退出码 0 并警告）。

.PARAMETER Zip
    要上传的 zip；默认取仓库根目录下的 Multifunction_mod-<版本>.zip，找不到就用最新的 Multifunction_mod-*.zip。

.PARAMETER Version
    版本号；默认读 Multifunction_mod/Meta/manifest.json。

.PARAMETER Url
    站点根地址（含 PathBase），例 https://your-host/dyson；默认 $env:DYSONTOOLS_URL。

.PARAMETER Token
    管理员 token（X-Admin-Token）；默认 $env:DYSONTOOLS_TOKEN。

.PARAMETER DryRun
    只打印将要发送的地址与字段，不联网。
#>
[CmdletBinding()]
param(
    [string]$Zip,
    [string]$Version,
    [string]$Url = $env:DYSONTOOLS_URL,
    [string]$Token = $env:DYSONTOOLS_TOKEN,
    [string]$Name,
    [string]$WebsiteUrl,
    [switch]$DryRun,
    [int]$TimeoutSec = 300
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$repoName = Split-Path -Leaf $root

# manifest 可能在仓库根下的 Meta/，也可能在子项目目录里（<项目>/Meta/manifest.json）
$manifestPath = @(
    (Join-Path $root 'Meta/manifest.json')
    (Get-ChildItem -Path $root -Filter manifest.json -Recurse -Depth 4 -File -ErrorAction SilentlyContinue |
        Where-Object { (Split-Path -Leaf $_.DirectoryName) -eq 'Meta' } |
        Sort-Object { $_.FullName.Length } | Select-Object -ExpandProperty FullName)
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

if (-not $manifestPath) { throw '找不到 manifest.json（Meta/manifest.json）' }
Write-Verbose "manifest: $manifestPath"
$manifest = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json

if (-not $Version) { $Version = $manifest.version_number }
if (-not $Name) { $Name = $manifest.name }
if (-not $WebsiteUrl) { $WebsiteUrl = $manifest.website_url }

if (-not $Zip) {
    $candidate = Join-Path $root "$repoName-$Version.zip"
    if (Test-Path $candidate) {
        $Zip = $candidate
    }
    else {
        $latest = @(Get-ChildItem $root -Filter "$repoName-*.zip" -File -ErrorAction SilentlyContinue) +
                  @(Get-ChildItem $root -Filter '*.zip' -File -ErrorAction SilentlyContinue) |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $latest) { throw "找不到发布包，请用 -Zip 指定" }
        $Zip = $latest.FullName
    }
}
if (-not (Test-Path $Zip)) { throw "找不到 zip：$Zip" }

$modInfo = [ordered]@{
    name           = $Name
    version_number = $Version
    website_url    = $WebsiteUrl
} | ConvertTo-Json -Compress

$sha256 = (Get-FileHash -Path $Zip -Algorithm SHA256).Hash.ToLowerInvariant()
$size = (Get-Item $Zip).Length

Write-Host "包      : $Zip ($size 字节, sha256 $sha256)"
Write-Host "版本    : $Version"
Write-Host "modInfo : $modInfo"

if ($DryRun -and -not $Url) {
    Write-Host '（-DryRun：未配置 DYSONTOOLS_URL，跳过地址拼接）'
    exit 0
}
if (-not $Url) { throw '缺少站点地址：用 -Url 或设置环境变量 DYSONTOOLS_URL（含 PathBase，例 https://your-host/dyson）' }
if (-not $Token -and -not $DryRun) { throw '缺少管理员 token：用 -Token 或设置环境变量 DYSONTOOLS_TOKEN' }

$endpoint = $Url.TrimEnd('/') + '/File/AdminUploadFile'
Write-Host "目标    : $endpoint"

if ($DryRun) {
    Write-Host '（-DryRun：未发送）'
    exit 0
}

# modInfo 走文件形式（-F "modInfo=<file"），避免 JSON 里的引号被 shell 吞掉
$tmp = [System.IO.Path]::GetTempFileName()
try {
    [System.IO.File]::WriteAllText($tmp, $modInfo, (New-Object System.Text.UTF8Encoding($false)))
    $curlArgs = @(
        '-sS', '-w', "`n%{http_code}", '-X', 'POST', $endpoint,
        '-H', "X-Admin-Token: $Token",
        '-F', "file=@$Zip",
        '-F', 'type=Mod',
        '-F', "modInfo=<$tmp",
        '--max-time', "$TimeoutSec"
    )
    $out = & curl.exe @curlArgs
}
finally {
    Remove-Item $tmp -ErrorAction SilentlyContinue
}

$text = ($out | Out-String).TrimEnd()
$lines = $text -split "`r?`n"
$status = $lines[-1]
$body = ($lines[0..([Math]::Max(0, $lines.Length - 2))] -join "`n").Trim()

Write-Host "服务端  : HTTP $status $body"

# 服务端按 md5 去重：同 md5 + 同文件名回 400「文件已存在」，按已发布处理
if ($body -match '文件已存在') {
    Write-Warning "服务端判定为重复文件（同 md5 + 同文件名），按已发布处理：$body"
    exit 0
}
if ($status -eq '200') {
    Write-Host '上传成功'
    exit 0
}

if ($status -eq '401') { Write-Error '401 未授权：X-Admin-Token 不正确' ; exit 2 }
Write-Error "上传失败（HTTP $status）：$body"
exit 2
