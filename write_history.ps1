# 写入提交历史到 提交Github.md
param(
    [string]$MdFile,
    [string]$Version,
    [string]$CommitMsg
)

$time = Get-Date -Format "yyyy-MM-dd HH:mm"
$record = "| $time | ``$Version`` | $CommitMsg |"

# 用 UTF8 读取（自动检测 BOM）
$content = [System.IO.File]::ReadAllText($MdFile, [System.Text.Encoding]::UTF8)

$marker = '<!-- HISTORY_START -->'
$tableHeader = "| 时间 | 版本 | 改动 |"

if ($content -match [regex]::Escape($tableHeader)) {
    # 表头已存在，在分隔线后插入新记录
    $content = $content -replace '(\|------\|------\|------\|)', "`$1`r`n$record"
}
else {
    # 首次：插入表头 + 记录
    $header = "`r`n$tableHeader`r`n|------|------|------|`r`n$record"
    $content = $content -replace [regex]::Escape($marker), "$marker$header"
}

# 写回 UTF-8 with BOM（保持与原文件一致）
$utf8Bom = [System.Text.UTF8Encoding]::new($true)
[System.IO.File]::WriteAllText($MdFile, $content, $utf8Bom)
