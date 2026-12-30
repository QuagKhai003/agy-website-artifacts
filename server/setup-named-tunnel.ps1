param(
  [Parameter(Mandatory=$true)]
  [string]$Hostname,                # Vi du: learn.tenmiencuaban.com
  [string]$TunnelName = "agy-learning",
  [int]$GatewayPort = 4580
)

$cf = "$env:USERPROFILE\.gemini\config\plugins\agy-website-artifacts\server\bin\cloudflared.exe"
if (-not (Test-Path $cf)) {
  Write-Error "Khong tim thay cloudflared.exe tai $cf"
  exit 1
}

Write-Host "1. Dang nhap Cloudflare (trinh duyet se mo ra de ban chon ten mien)..." -ForegroundColor Cyan
if (-not (Test-Path "$env:USERPROFILE\.cloudflared\cert.pem")) {
  & $cf tunnel login
}

Write-Host "2. Tao Named Tunnel '$TunnelName'..." -ForegroundColor Cyan
& $cf tunnel create $TunnelName

Write-Host "3. Gan ban ghi DNS '$Hostname' vao tunnel '$TunnelName'..." -ForegroundColor Cyan
& $cf tunnel route dns $TunnelName $Hostname

$cred = Get-ChildItem "$env:USERPROFILE\.cloudflared\*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$tunnelId = [System.IO.Path]::GetFileNameWithoutExtension($cred.Name)
$cfgPath = "$env:USERPROFILE\.cloudflared\config.yml"

@"
tunnel: $tunnelId
credentials-file: $($cred.FullName)

ingress:
  - hostname: $Hostname
    service: http://127.0.0.1:$GatewayPort
  - service: http_status:404
"@ | Set-Content -Encoding UTF8 $cfgPath

Write-Host "4. Hoan tat! File cau hinh da luu tai: $cfgPath" -ForegroundColor Green
Write-Host "Chay tunnel co dinh bat ky luc nao bang lenh:" -ForegroundColor Yellow
Write-Host "  `"$cf`" tunnel --protocol http2 run $TunnelName" -ForegroundColor White
Write-Host "Link Portal co dinh cua ban: https://$Hostname/" -ForegroundColor Green
