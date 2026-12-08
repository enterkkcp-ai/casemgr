# ฝากหน้าคั่นกัน /u/1 ขึ้น GitHub Pages (ฟรี) — รันครั้งเดียวหลังมีบัญชี GitHub ใหม่ / รันซ้ำเมื่อ launcher เปลี่ยน
# วิธีรัน:  cd D:\Project\CaseMgr-live\launcher ; powershell -ExecutionPolicy Bypass -File .\publish.ps1
# (ใช้ได้ทั้ง Windows PowerShell 5.1 และ pwsh 7)
# 8 ธ.ค. 69: เดิม $ErrorActionPreference='Stop' — PowerShell 5.1 ถือข้อความ stderr ของ gh/git (เช่น "github.com" จาก gh auth status)
#   เป็น NativeCommandError แล้วหยุดทั้งสคริปต์ทันที แม้ล็อกอินอยู่ → ใช้ 'Continue' แล้วตรวจ $LASTEXITCODE เองทุกจุดที่ต้อง (Need)
$ErrorActionPreference = 'Continue'
$PSNativeCommandUseErrorActionPreference = $false
function Need($what) { if ($LASTEXITCODE -ne 0) { Write-Host "❌ $what ล้ม (exit $LASTEXITCODE) — หยุด" -ForegroundColor Red; exit 1 } }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Write-Host "❌ ไม่พบ gh (GitHub CLI) — ติดตั้ง: winget install GitHub.cli" -ForegroundColor Red; exit 1 }
Set-Location $PSScriptRoot
# ใช้บัญชี GitHub ที่ล็อกอินอยู่ ถ้าบัญชีนั้นสร้าง repo ไม่ได้ → ล็อกอินบัญชีใหม่
gh auth status *> $null
if ($LASTEXITCODE -ne 0 -or $args -contains '-new') { gh auth login --web --git-protocol https; Need 'gh auth login' }
$u = "$(gh api user --jq .login 2>$null)".Trim(); Need 'gh api user'
if (-not $u) { Write-Host '❌ อ่านชื่อบัญชี GitHub ไม่ได้ — รัน gh auth login แล้วลองใหม่' -ForegroundColor Red; exit 1 }
Write-Host "บัญชี GitHub: $u"
if (-not (Test-Path .git)) { git init -q -b main }
git add -A; git commit -q -m "launcher" *> $null   # ไม่มีอะไรเปลี่ยน = exit 1 ปกติ ไม่หยุด
if ((git remote 2>$null) -contains 'origin') { git remote remove origin 2>$null }
gh repo view "$u/casemgr" *> $null
if ($LASTEXITCODE -ne 0) {
  gh repo create "$u/casemgr" --public --description "CaseMgr launcher"
  if ($LASTEXITCODE -ne 0) { Write-Host "สร้าง repo ไม่ได้ (บัญชีนี้ถูกระงับ/กำลังลบ) → ล็อกอินบัญชีใหม่: รันซ้ำแบบ .\publish.ps1 -new" -ForegroundColor Yellow; exit 1 }
}
git remote add origin "https://github.com/$u/casemgr.git"; Need 'git remote add'
git push -u -f origin main; Need 'git push'
gh api -X POST "repos/$u/casemgr/pages" -f "source[branch]=main" -f "source[path]=/" *> $null   # เปิด Pages ไว้แล้ว = 409 ปกติ
$url = "https://$($u.ToLower()).github.io/casemgr/"
Set-Clipboard -Value $url
Write-Host ""
Write-Host "✅ หน้าคั่น: $url  (คัดลอกไว้ในคลิปบอร์ดแล้ว — รอ 1–2 นาทีให้ GitHub สร้างหน้า)"
Write-Host "➡ วาง URL นี้ที่แท็บ 'ตั้งค่า' คอลัมน์ S แถว 'หน้าคั่นกัน /u/1 (URL · ว่าง = ปิด)'  (หรือบอก Claude ให้ใส่ให้)"
