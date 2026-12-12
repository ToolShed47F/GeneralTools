# スタートの「すべて」を一覧表示にする

**状態: 未検証**(VirtualBox上の検証用PCで値の書き込みまで実施。反映の確認はまだ)

ユーザーごとの設定です。**表示を変えたいユーザー本人** でサインインして、普通のPowerShellで実行します(管理者不要)。

## 設定

```powershell
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Start'
New-Item -Path $key -Force | Out-Null
Set-ItemProperty -Path $key -Name AllAppsViewMode -Value 2 -Type DWord

```

| 値 | 表示 |
|---|---|
| 0 | カテゴリ |
| 1 | グリッド |
| 2 | 一覧 |

## スタートメニューを再起動して反映

自分のセッションのものだけ止める(他のユーザーのものは権限がなく止められない):

```powershell
Get-Process StartMenuExperienceHost -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId | Stop-Process -Force

```

## 確認

```powershell
Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Start' -Name AllAppsViewMode

```

## メモ

- スタートのピン留めをコマンドで外す方法(Shell.Application の Verbs)は、Windows 11 では E_ACCESSDENIED で拒否される(手動では外せる)
