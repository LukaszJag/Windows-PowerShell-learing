#firefox_hobby_open_tabs_quick

cd C:\Users\lukas\Desktop\Scripts_Field\Firefox\hobby

#1 - links_hobby_1.txt

Start-Process firefox.exe
Get-Content .\links_hobby_1.txt | ForEach-Object { Start-Sleep -Seconds 3 } { Start-Process $_ }
