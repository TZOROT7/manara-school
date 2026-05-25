Write-Host "=== تثبيت خادم منارة التعليم الذكي كخدمة تشغيل تلقائي ===" -ForegroundColor Cyan

$taskName = "ManaraSchoolServer"
$scriptPath = "C:\ayman\start.ps1"
$nodePath = (Get-Command node).Source

# Test if running as Admin
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "الرجاء تشغيل هذا السكربت كـ Administrator (زر يمين > Run as Administrator)" -ForegroundColor Red
    exit 1
}

Write-Host "1. التحقق من Node.js..." -ForegroundColor Yellow
if (-not (Test-Path $nodePath)) {
    Write-Host "Node.js غير مثبت! الرجاء تثبيته من https://nodejs.org" -ForegroundColor Red
    exit 1
}
Write-Host "   Node.js موجود: $nodePath" -ForegroundColor Green

Write-Host "2. إنشاء مهمة في Task Scheduler..." -ForegroundColor Yellow
# Remove old task if exists
schtasks /Delete /TN $taskName /F 2>$null

# Create task to run at system startup
schtasks /Create /TN $taskName /TR "powershell.exe -ExecutionPolicy Bypass -File '$scriptPath'" /SC ONSTART /DELAY 0000:30 /RL HIGHEST /F

if ($LASTEXITCODE -eq 0) {
    Write-Host "   تم إنشاء المهمة بنجاح!" -ForegroundColor Green
} else {
    Write-Host "   فشل إنشاء المهمة" -ForegroundColor Red
    exit 1
}

Write-Host "3. تشغيل السيرفر الآن..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File '$scriptPath'" -WindowStyle Hidden

Write-Host ""
Write-Host "=== تم التثبيت بنجاح! ===" -ForegroundColor Green
Write-Host "الخادم سيعمل تلقائياً عند تشغيل الجهاز" -ForegroundColor Green
Write-Host "يمكنك الوصول للسيرفر على: http://localhost:3000/ayman.html" -ForegroundColor Cyan
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notlike '*Loopback*' -and $_.PrefixOrigin -ne 'Duplicate' }).IPAddress | Select-Object -First 1
if ($ip) {
    Write-Host "أو من الأجهزة الأخرى على الشبكة: http://$($ip):3000/ayman.html" -ForegroundColor Cyan
}
Write-Host ""
Write-Host "لإيقاف الخدمة: schtasks /End /TN $taskName" -ForegroundColor Gray
Write-Host "لإزالة الخدمة: schtasks /Delete /TN $taskName /F" -ForegroundColor Gray
