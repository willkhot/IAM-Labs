# Regenerates architecture.png from architecture.html using headless Edge/Chrome.
$dir = $PSScriptRoot
$browser = @(
  "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
  "C:\Program Files\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
Start-Process $browser -Wait -ArgumentList "--headless","--disable-gpu","--hide-scrollbars","--window-size=1600,1010","--screenshot=$dir\architecture.png","file:///$($dir -replace '\\','/')/architecture.html"
