# Read-only proof that the B2 and Google backups decrypt, plus their sizes.
# Writes nothing to B2 or Google, deletes nothing, prints no secrets.
# Run:  powershell -ExecutionPolicy Bypass -File .\verify-backups.ps1
# To prove the Bitwarden copy works, point -B2Conf / -GConf at the copies you saved there.
param(
  [string]$Rc     = "C:\Users\Matt\Desktop\rclone.exe",
  [string]$B2Conf = "C:\Personal\Code Claude\Rclone\rclone-recovered.conf",
  [string]$GConf  = "C:\Users\Matt\.rclone.conf",
  [string]$Out    = "C:\Personal\Homelab\verify-backups-$(Get-Date -Format yyyy-MM-dd).txt"
)
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$net = @('--retries','1','--low-level-retries','2','--contimeout','15s','--timeout','60s')

function Step($title, $argList) {
  "`n=== $title"
  $res = & $Rc @argList @net 2>&1
  $ok = ($LASTEXITCODE -eq 0)
  $res | Select-Object -First 15
  if ($ok) { "  -> OK" } else { "  -> FAILED (exit $LASTEXITCODE)" }
}

& {
  "Backup verification  $(Get-Date)"
  "B2 config:     $B2Conf"
  "Google config: $GConf"

  Step "Q2  B2 decrypts (expect readable folder names)" @('lsf','BackBlaze_Crypt:','--max-depth','1','--config',$B2Conf)
  Step "Q3  Google decrypts (expect readable folder names)" @('lsf','Google_Crypt:','--max-depth','1','--config',$GConf)

  "`n=== Q8  B2 bucket sizes (current files, then including hidden old versions; Final-for-HDDs can take 30+ min)"
  foreach ($b in 'CryptData','Exos-Backup','Final-for-HDDs') {
    Step "$b  current"            @('size',"BackBlaze:$b",'--config',$B2Conf)
    Step "$b  incl. old versions" @('size',"BackBlaze:$b",'--b2-versions','--config',$B2Conf)
  }

  Step "Q13  Google account usage / plan quota" @('about','Google:','--config',$GConf)
  Step "Q13  Google_Crypt size (can take a while)" @('size','Google_Crypt:','--config',$GConf)
} | Tee-Object -FilePath $Out

"`nSaved to $Out"
