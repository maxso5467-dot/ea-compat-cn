# 用本机已安装的 EA 导出工程中的所有图。仅处理自己信任的本地文件。
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Project,
    [Parameter(Mandatory=$true)][string]$Output
)
$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) { throw '请用 32 位 Windows PowerShell 打开此脚本，见 README。' }
$source = Get-Item -LiteralPath $Project
if ($source.PSIsContainer -or $source.Extension -notin '.eap','.eapx') { throw '请选择本地 .eap 或 .eapx 工程。' }
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
if ($target.Length -gt 68) { throw '请给旧版 EA 使用短输出路径，例如 D:\UMLout' }
if (Test-Path -LiteralPath $target) { throw '请使用全新的输出目录，避免覆盖已有文件。' }
$null = [IO.Directory]::CreateDirectory($target)
$copy = Join-Path $target 'model.eap'
$repo = $null
$opened = $false
$owned = $false
try {
    # 调用前先保存并关闭源工程。当前脚本只打开独立副本。
    [IO.File]::Copy($source.FullName,$copy,$false)
    $repo = New-Object -ComObject EA.Repository
    if ($repo.ConnectionString) { throw '检测到已打开的工程，已停止。' }
    $owned = $true
    Write-Output "正在打开副本"
    $opened = $repo.OpenFile($copy)
    if (!$opened) { throw '无法打开副本，请核对版本及 Jet 4.0 选项。' }
    Write-Output "正在读取图号"
    $api = $repo.GetProjectInterface()
    [xml]$data = $repo.SQLQuery('SELECT Diagram_ID FROM t_diagram ORDER BY Diagram_ID')
    $count = 0
    foreach ($row in $data.SelectNodes('//Row')) {
        $id = [int]$row.Diagram_ID
        $diagram = $repo.GetDiagramByID($id)
        $dest = "$target\ea$id.png"
        Write-Output "正在导出图号 $id"
        $repo.OpenDiagram($id)
        Write-Output "正在写入 PNG"
        try {
            $success = $api.PutDiagramImageToFile($diagram.DiagramGUID,"$dest",1)
            if (!$success -or
                !(Test-Path -LiteralPath $dest) -or (Get-Item -LiteralPath $dest).Length -eq 0) {
                throw "导图失败，图号 $id"
            }
        } finally { $repo.CloseDiagram($id) }
        $count++
    }
    if (!$count) { throw '未读到图，请检查工程。' }
    Write-Output "导出 $count 张图。输出目录里的 model.eap 是工程副本，请勿公开敏感材料。"
} finally {
    if ($owned) {
        try { if ($opened) { $repo.CloseFile() } } finally { $repo.Exit() }
    }
}
