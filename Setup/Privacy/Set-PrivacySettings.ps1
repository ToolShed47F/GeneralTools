<#
.SYNOPSIS
    キッティング用: 初回ログオン時のプライバシー設定ウィザードとアニメーションを出さず、
    ウィザードの各項目をポリシーでオフにする(PC全体)。

.NOTES
    状態: ウィザード/アニメーションの抑止は検証済み、各項目のオフは未検証。
    管理者として開いたPowerShellで実行すること。
    「エクスペリエンスの調整」はユーザーごとの設定のため、README の手順で各ユーザーで実行する。
#>
$ErrorActionPreference = 'Stop'

function Set-Policy {
    param([string]$Path, [string]$Name, [int]$Value)
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type DWord
    Write-Host "[OK] $Path\$Name = $Value" -ForegroundColor Green
}

$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows'

# --- 初回ログオン時の画面を出さない(検証済み) ---
Set-Policy "$p\OOBE" 'DisablePrivacyExperience' 1   # プライバシー設定のウィザード
Set-Policy 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableFirstLogonAnimation' 0   # 「こんにちは」アニメーション

# --- ウィザードの各項目をオフ(未検証) ---
Set-Policy "$p\LocationAndSensors" 'DisableLocation' 1                                # 位置情報
Set-Policy 'HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice' 'AllowFindMyDevice' 0  # デバイスの検索
Set-Policy "$p\DataCollection" 'AllowTelemetry' 1                                     # 診断データ(1=必須のみ。Enterprise/Educationなら0で最小)
Set-Policy 'HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization' 'AllowInputPersonalization' 0   # 手書きと入力の改善
Set-Policy "$p\AdvertisingInfo" 'DisabledByGroupPolicy' 1                             # 広告ID

Write-Host "`n反映されない場合は再起動してください。"
