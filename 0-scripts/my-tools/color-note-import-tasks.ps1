# 1. Get the current text from the clipboard
$text = Get-Clipboard -Raw

if ($text) {
    # 2. Remove "[ ]" (including any optional spaces inside or immediately after it)
    $text = $text -replace '\[\s?\]\s*', ''

    # 3. Insert a newline before every number followed by a dot (e.g., 12., 3., 31.)
    # This uses a negative lookahead (?!\d) to avoid breaking decimals like "1.5" or "3.14"
    $text = $text -replace '(?<!^)\s*(?=\b\d+\.(?!\d))', "`r`n"

    # 4. Copy the modified text back to the clipboard
    Set-Clipboard -Value $text

    # Output the result to the console for verification
    Write-Host "Clipboard text modified and updated successfully!" -ForegroundColor Green
    Write-Host "--- Modified Text ---"
    Write-Host $text
} else {
    Write-Warning "Your clipboard does not contain any text to modify."
}