Param (
    # پروفایل بیلد: اگر وارد نکنی، ازت پرسیده می‌شود
    [ValidateSet('DomainBase','inside_ip','ipBase')]
    [string]$Profile,

    # مسیر Nginx 
    [string]$NginxRoot = 'D:\front\nginx-1.28.0'
)

$ErrorActionPreference = 'Stop'

# مسیرها
$nginxRoot = $NginxRoot.TrimEnd('\')
$buildBackupRoot = Join-Path $nginxRoot 'buildBackup'
$destHtml = Join-Path $nginxRoot 'html'

if (-not (Test-Path $buildBackupRoot)) {
    throw "Build backup path not found: $buildBackupRoot"
}

# اگر پروفایل داده نشده، از کاربر بپرس
if (-not $Profile) {
    Write-Host ""
    Write-Host "Which build do you want to deploy?"
    Write-Host "  1)DomainBase: saher.iacpa.ir"
    Write-Host "  2)inside_ip: 100.31:8086"
    Write-Host "  3)ipBase: 100.95:8086"
    $c = Read-Host "Enter choice number"
    switch ($c) {
        '1' { $Profile = 'DomainBase' }
        '2' { $Profile = 'inside_ip'  }
        '3' { $Profile = 'ipBase'     }
        default { throw "Invalid selection." }
    }
}

# مسیر سورس انتخاب‌شده
$src = Join-Path $buildBackupRoot $Profile
if (-not (Test-Path $src)) {
    throw "Build source path not found: $src"
}

# ساخت مقصد اگر وجود ندارد
if (-not (Test-Path $destHtml)) {
    New-Item -ItemType Directory -Path $destHtml | Out-Null
}

Write-Host ""
Write-Host "Deploying (MERGE) profile: $Profile"
Write-Host "Source: $src"
Write-Host "Destination: $destHtml"
Write-Host "Copying files..." -ForegroundColor Cyan

# فقط کپی محتویات داخل html (بدون حذف فایل‌های اضافه مقصد)
# /E: شامل زیرپوشه‌ها (حتی خالی) - /IT: فایل‌های با اختلاف زمان را هم کپی کن
& robocopy $src $destHtml '/E' '/IT' '/R:2' '/W:1' '/NFL' '/NDL' '/NP' '/NJH' '/NJS' '/MT:16' | Out-Null
$rc = $LASTEXITCODE
if ($rc -ge 8) { throw "Robocopy failed with exit code $rc" }

Write-Host "Deployment completed successfully." -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to close (:"