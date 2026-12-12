# New-SetupLocalUsers.ps1

PCキッティング時に、ローカルの管理者ユーザーと使用者ユーザーを作成し、初回起動時に作った作業用ユーザー(設定ユーザー)を削除するPowerShellスクリプトです。

**状態: 手で実行するコマンドは検証済み、スクリプト版は未検証**

## できること

- 管理者ユーザーを作成して Administrators グループに追加(パスワード無期限)
- 使用者ユーザーを作成して Users グループに追加(標準ユーザー)
- 指定した作業用ユーザーを削除し、`C:\Users` 配下のプロファイルも削除
- 同じ名前のユーザーが既にいれば作成せずスキップ(何度実行しても同じ結果)
- パスワードは実行時に入力(スクリプトに書かない)
- `-WhatIf` で、実際には何も変更せずに実行内容だけを確認できる
- グループはSIDで指定しているので、OSの言語に関係なく動く

## 動作確認環境

- Windows 11(VirtualBox上の検証用PC)
- Windows PowerShell 5.1

## 使い方

PowerShellを **管理者として実行** で開いて実行します。

```powershell
Set-ExecutionPolicy -Scope Process Bypass

# 管理者と使用者を作成
.\New-SetupLocalUsers.ps1 -AdminName kanri -UserName tanaka -UserFullName "田中 太郎"

# 作業用ユーザーの削除まで行う(削除するユーザー以外でログオンして実行)
.\New-SetupLocalUsers.ps1 -AdminName kanri -UserName tanaka -RemoveUser "設定ユーザー"

# 確認だけ(何も変更しない)
.\New-SetupLocalUsers.ps1 -AdminName kanri -UserName tanaka -RemoveUser "設定ユーザー" -WhatIf
```

| パラメーター | 内容 |
|---|---|
| AdminName | 管理者ユーザーのログオン名(必須) |
| AdminFullName | 管理者ユーザーのフルネーム(既定: 管理者) |
| UserName | 使用者ユーザーのログオン名(必須) |
| UserFullName | 使用者ユーザーのフルネーム |
| RemoveUser | 削除する作業用ユーザー名(省略時は削除しない) |

## 手で実行する場合のコマンド

```powershell
# 管理者ユーザー
$pw = Read-Host "パスワード" -AsSecureString
New-LocalUser -Name "kanri" -Password $pw -FullName "管理者" -PasswordNeverExpires
Add-LocalGroupMember -SID "S-1-5-32-544" -Member "kanri"   # Administrators

# 使用者ユーザー
$pw = Read-Host "パスワード" -AsSecureString
New-LocalUser -Name "tanaka" -Password $pw -FullName "田中 太郎"
Add-LocalGroupMember -SID "S-1-5-32-545" -Member "tanaka"  # Users

# 確認
Get-LocalUser
Get-LocalGroupMember -SID "S-1-5-32-544"

# 作業用ユーザーとプロファイルの削除
Remove-LocalUser -Name "設定ユーザー"
Get-CimInstance Win32_UserProfile | Where-Object LocalPath -like "*設定ユーザー*" | Remove-CimInstance
```

## 注意

- 管理者として開いていないと「アクセスは拒否されました」になる(プロンプトが `C:\Windows\system32>` なら管理者)
- ドメイン参加中のPCでは、ドメインのパスワードポリシー(既定: 7文字以上、大文字・小文字・数字・記号のうち3種類以上)がローカルユーザーにもかかる
- `-PasswordNeverExpires` を付けないユーザーは、有効期限(既定42日)が来るとログオン時に変更を求められる

## パスワードを空にする(検証用PC向け)

**状態: 検証済み**

管理者のPowerShellで実行します。

```powershell
Set-LocalUser -Name "tanaka" -Password (New-Object System.Security.SecureString)
Set-LocalUser -Name "kanri" -Password (New-Object System.Security.SecureString)

```

- `Get-LocalUser` の `PasswordRequired` は True のまま表示されることがある。確認はサインインし直して、パスワードなしで入れるかどうかで行う
- Windows の既定では、空パスワードのアカウントは画面からのサインインにしか使えない(`LimitBlankPasswordUse = 1`)。ネットワーク越しのログオンや、VirtualBox の guestcontrol では使えない
- 空パスワードの管理者アカウントは、検証用のVM以外では作らない
