# 初回ログオンのウィザード抑止とプライバシー設定のオフ

| 内容 | 状態 |
|---|---|
| プライバシー設定ウィザード・「こんにちは」アニメーションを出さない | **検証済み** |
| ウィザードの各項目(位置情報、デバイスの検索、診断データ、手書きと入力、広告ID、エクスペリエンスの調整)をオフにする | **未検証** |

ウィザードを出さない設定は「選ぶ画面を出さない」だけで、中身はWindowsの既定値のまま(オンの項目もある)。そのため各項目のオフも合わせて設定する。

## 使い方

PowerShellを **管理者として実行** で開いて実行します。PC全体に効きます。

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Set-PrivacySettings.ps1

```

「エクスペリエンスの調整」だけはユーザーごとの設定なので、使用者ユーザーでログオンして実行します(管理者権限は不要)。

```powershell
New-Item "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Force | Out-Null
Set-ItemProperty "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name DisableTailoredExperiencesWithDiagnosticData -Value 1 -Type DWord

```

## 設定するレジストリ

| 項目 | キー | 値 |
|---|---|---|
| プライバシー設定ウィザード | HKLM\SOFTWARE\Policies\Microsoft\Windows\OOBE | DisablePrivacyExperience = 1 |
| 初回ログオンのアニメーション | HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System | EnableFirstLogonAnimation = 0 |
| 位置情報 | HKLM\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors | DisableLocation = 1 |
| デバイスの検索 | HKLM\SOFTWARE\Policies\Microsoft\FindMyDevice | AllowFindMyDevice = 0 |
| 診断データ | HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection | AllowTelemetry = 1(必須のみ。Enterprise/Educationなら0で最小) |
| 手書きと入力の改善 | HKLM\SOFTWARE\Policies\Microsoft\InputPersonalization | AllowInputPersonalization = 0 |
| 広告ID | HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo | DisabledByGroupPolicy = 1 |
| エクスペリエンスの調整 | HKCU\SOFTWARE\Policies\Microsoft\Windows\CloudContent | DisableTailoredExperiencesWithDiagnosticData = 1 |

## 確認方法

設定 →「プライバシーとセキュリティ」で、各項目が「組織によって管理されています」と表示されてオフになっていればOK。反映されないときは再起動する。
