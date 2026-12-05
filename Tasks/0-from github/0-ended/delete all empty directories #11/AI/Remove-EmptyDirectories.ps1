# Prompt user for the path and clean up accidental quotes/spaces
$targetPath = (Read-Host "Enter the directory path").Trim().Trim('"', "'")

# Validate that the input is not empty and points to an existing directory
if ([string]::IsNullOrWhiteSpace($targetPath) -or -not (Test-Path -LiteralPath $targetPath -PathType Container)) {
    Write-Host "Error: The path '$targetPath' does not exist or is not a directory." -ForegroundColor Red
}
else {
    $resolvedPath = (Get-Item -LiteralPath $targetPath -Force).FullName
    $deletedDirs = [System.Collections.Generic.List[string]]::new()

    # Get all subdirectories (excluding symlinks/junctions) sorted deepest-first
    # so nested empty directories are handled in a single pass
    $directories = @(
        Get-ChildItem -LiteralPath $resolvedPath -Directory -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object { -not ($_.Attributes -band [System.IO.FileAttributes]::ReparsePoint) } |
        Sort-Object { $_.FullName.Length } -Descending
    )

    foreach ($dir in $directories) {
        try {
            # Check if directory contains any files or subfolders (including hidden/system items)
            $hasItems = Get-ChildItem -LiteralPath $dir.FullName -Force -ErrorAction Stop | Select-Object -First 1

            if ($null -eq $hasItems) {
                Remove-Item -LiteralPath $dir.FullName -Force -ErrorAction Stop
                $deletedDirs.Add($dir.FullName)
            }
        }
        catch {
            Write-Warning "Could not process '$($dir.FullName)': $_"
        }
    }

    # Display the total count and each deleted directory on a new line
    Write-Host "`nTotal empty directories deleted: $($deletedDirs.Count)" -ForegroundColor Green

    if ($deletedDirs.Count -gt 0) {
        Write-Host "Deleted directories:"
        foreach ($dirPath in $deletedDirs) {
            Write-Host $dirPath
        }
    }
}