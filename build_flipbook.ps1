$projectDir = "C:\Users\fordo\.gemini\antigravity\scratch\ford-on-food-flipbook"
$pagesDir = Join-Path $projectDir "pages"
$templatePath = Join-Path $projectDir "template.html"
$outPath = Join-Path $projectDir "20-years-with-ford-on-food.html"

$template = [System.IO.File]::ReadAllText($templatePath, [System.Text.Encoding]::UTF8)
$files = Get-ChildItem $pagesDir -Filter "page-*.jpg" | Sort-Object Name

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("const PAGES = [")
for ($i = 0; $i -lt $files.Count; $i++) {
    $bytes = [System.IO.File]::ReadAllBytes($files[$i].FullName)
    $b64 = [System.Convert]::ToBase64String($bytes)
    $comma = if ($i -lt ($files.Count - 1)) { "," } else { "" }
    [void]$sb.AppendLine("  `"data:image/jpeg;base64,$b64`"$comma")
}
[void]$sb.Append("];")

$finalHtml = $template.Replace("/*__PAGES_DATA__*/", $sb.ToString())
[System.IO.File]::WriteAllText($outPath, $finalHtml, [System.Text.Encoding]::UTF8)

$fi = Get-Item $outPath
$mb = [Math]::Round($fi.Length / 1MB, 2)
Write-Output "Built self-contained flipbook: $($fi.FullName)"
Write-Output "Pages embedded: $($files.Count)"
Write-Output "Final file size: $mb MB ($($fi.Length) bytes)"
