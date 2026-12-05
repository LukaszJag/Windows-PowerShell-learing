# 1. Get path from clipboard (compatible with all PowerShell versions)
$clipboardText = Get-Clipboard

# If the clipboard returned an array of lines, join them into a single string
if ($clipboardText -is [array]) {
    $clipboardText = $clipboardText -join "`n"
}

if ([string]::IsNullOrWhiteSpace($clipboardText)) {
    Write-Error "Clipboard is empty or does not contain text."
    exit
}

# Trim whitespace and strip double/single quotes that Windows adds when using "Copy as path"
$path = $clipboardText.Trim().Trim('"').Trim("'").Trim()

# 2. Verify the path exists and is a directory (using -LiteralPath for spaces/special characters)
if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Write-Error "The path '$path' is not a valid directory or could not be found."
    exit
}

Write-Host "Reading directory: $path"

# 3. Define extensions to exclude (to avoid copying binary files)
$excludeExtensions = @(
    '.exe', '.dll', '.zip', '.tar', '.gz', '.7z', '.rar', 
    '.png', '.jpg', '.jpeg', '.gif', '.ico', '.pdf', 
    '.mp4', '.mp3', '.wav', '.avi', '.iso', '.bin', '.pdb', '.log'
)

# 4. Get all files recursively (using -LiteralPath to support exact naming)
$files = Get-ChildItem -LiteralPath $path -File -Recurse | Where-Object { $_.Extension -notin $excludeExtensions }

if ($files.Count -eq 0) {
    Write-Host "No text-based files found in the directory."
    exit
}

# 5. Build the output text
$output = [System.Text.StringBuilder]::new()

foreach ($file in $files) {
    # Format the header for each file (using $file.Name instead of $file.FullName)
    $output.AppendLine("================================================================================")
    $output.AppendLine("FILE: $($file.Name)")
    $output.AppendLine("================================================================================")
    
    try {
        # Use -LiteralPath for individual file reading to handle unusual file names
        $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop
        $output.AppendLine($content)
    } catch {
        $output.AppendLine("[Error reading file: $_]")
    }
    
    # Add spacing between files
    $output.AppendLine()
    $output.AppendLine()
}

# 6. Set the aggregated text back to the clipboard
$resultString = $output.ToString()
if ($resultString.Trim()) {
    Set-Clipboard -Value $resultString
    Write-Host "Successfully processed $($files.Count) files. The contents have been copied to your clipboard."
} else {
    Write-Host "No content was generated to copy."
}