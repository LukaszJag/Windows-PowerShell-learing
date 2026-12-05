#make short powershell script that get path from clipboard and get input line by line and make directory for every line named like line

# https://aistudio.google.com/prompts/14TQlUOKyEga-qCgz-TBuX8r0tT3OZjLg
#Here is a short PowerShell script to do this.
#It gets the target path from your clipboard, prompts you for lines (you can paste the entire list at once), and automatically replaces invalid characters like : (found in item 3) with a - so Windows won't throw an error.




$targetPath = Get-Clipboard
Write-Host "Creating folders in: $targetPath"
Write-Host "Paste/enter folder names (press Enter on an empty line to finish):"

while ($line = Read-Host) {
    # Remove/replace characters not allowed in Windows folder names (\ / : * ? " < > |)
    $safeName = $line -replace '[\\/:*?"<>|]', '-'
    New-Item -Path (Join-Path $targetPath $safeName) -ItemType Directory -Force | Out-Null
}

Write-Host "Done!" -ForegroundColor Green