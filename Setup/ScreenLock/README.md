# 画面ロックを15分にする

**状態: 一部検証**(VirtualBox上の検証用PCで値の書き込みを確認。再起動後の動作は未確認)

一定時間操作がないと画面をロックする設定です(PC全体に効く)。PowerShellを **管理者として実行** で開いて実行します。

## 設定

```powershell
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name InactivityTimeoutSecs -Value 900 -Type DWord

```

- 値は秒(900 = 15分)
- 反映には **再起動** が必要

## 確認

```powershell
Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name InactivityTimeoutSecs

```

## 元に戻す

```powershell
Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name InactivityTimeoutSecs

```

グループポリシーでは「コンピューターの構成 > Windows の設定 > セキュリティの設定 > ローカル ポリシー > セキュリティ オプション > 対話型ログオン: コンピューターの非アクティブ状態の制限」と同じ設定です。
