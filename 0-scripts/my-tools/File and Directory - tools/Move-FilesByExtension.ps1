& {
    # 1. Ask for original directory
    $sourceInput = (Read-Host "Enter the original directory path").Trim(' ', '"', "'")
    if ([string]::IsNullOrWhiteSpace($sourceInput) -or -not (Test-Path -LiteralPath $sourceInput -PathType Container)) {
        Write-Host "Error: The original directory does not exist." -ForegroundColor Red
        return
    }

    $sourceFullPath = (Get-Item -LiteralPath $sourceInput -Force).FullName
    $sourceBase = $sourceFullPath.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar

    # 2. Ask for extensions (separated by space)
    $extInput = Read-Host "Enter file extension(s) separated by space (e.g. .txt .png .zip)"
    $extensions = @(
        $extInput -split '\s+' |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
        ForEach-Object {
            $ext = $_.Trim().TrimStart('*')
            if (-not $ext.StartsWith('.')) {
                $ext = ".$ext"
            }
            if ($ext.Length -gt 1) {
                $ext
            }
        } |
        Select-Object -Unique
    )

    if ($extensions.Count -eq 0) {
        Write-Host "Error: No valid extensions provided." -ForegroundColor Red
        return
    }

    # 3. Ask for target directory
    $targetInput = (Read-Host "Enter the target directory path").Trim(' ', '"', "'")
    if ([string]::IsNullOrWhiteSpace($targetInput)) {
        Write-Host "Error: Target directory cannot be empty." -ForegroundColor Red
        return
    }

    $targetFullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($targetInput)
    if ($targetFullPath.Length -gt 3) {
        $targetFullPath = $targetFullPath.TrimEnd('\', '/')
    }

    if (Test-Path -LiteralPath $targetFullPath -PathType Leaf) {
        Write-Host "Error: Target path points to an existing file, not a directory." -ForegroundColor Red
        return
    }

    if ($sourceFullPath.TrimEnd('\', '/').Equals($targetFullPath.TrimEnd('\', '/'), [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Host "Error: Target directory cannot be the same as the original directory." -ForegroundColor Red
        return
    }

    $targetBase = $targetFullPath.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar

    # Scan for matching files
    Write-Host "`nScanning for files matching: $($extensions -join ', ') ..." -ForegroundColor Cyan
    $filesToMove = @(
        Get-ChildItem -LiteralPath $sourceFullPath -Recurse -File |
        Where-Object {
            ($_.Extension -in $extensions) -and
            (-not $_.FullName.StartsWith($targetBase, [System.StringComparison]::OrdinalIgnoreCase))
        }
    )

    if ($filesToMove.Count -eq 0) {
        Write-Host "No matching files found." -ForegroundColor Yellow
        return
    }

    Write-Host "Found $($filesToMove.Count) file(s). Moving..." -ForegroundColor Cyan

    $movedCount = 0
    $skippedCount = 0
    $errorCount = 0

    foreach ($file in $filesToMove) {
        $relativePath = $file.FullName.Substring($sourceBase.Length)
        $destFilePath = Join-Path -Path $targetFullPath -ChildPath $relativePath
        $destDir = [System.IO.Path]::GetDirectoryName($destFilePath)

        try {
            if (-not (Test-Path -LiteralPath $destDir -PathType Container)) {
                [void][System.IO.Directory]::CreateDirectory($destDir)
            }

            if (Test-Path -LiteralPath $destFilePath) {
                Write-Host "[SKIPPED] Already exists: $destFilePath" -ForegroundColor Yellow
                $skippedCount++
                continue
            }

            Move-Item -LiteralPath $file.FullName -Destination $destFilePath -Force -ErrorAction Stop
            Write-Host "[MOVED] $relativePath" -ForegroundColor Green
            $movedCount++
        }
        catch {
            Write-Host "[ERROR] Failed to move '$($file.FullName)': $_" -ForegroundColor Red
            $errorCount++
        }
    }

    Write-Host "`nFinished! Moved: $movedCount | Skipped: $skippedCount | Errors: $errorCount" -ForegroundColor Cyan
}