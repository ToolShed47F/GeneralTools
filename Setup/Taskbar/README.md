# タスクバーをエクスプローラーとEdgeだけにする

**状態: 未検証**(VirtualBox上の検証用PCでファイルとポリシーの書き込みまで実施。反映の確認はまだ)

PowerShellを **管理者として実行** で開いて実行します。

## 1. タスクバーの内容を書いたXMLを置く

```powershell
New-Item -Path 'C:\ProgramData\Kitting' -ItemType Directory -Force | Out-Null
@'
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate
    xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification"
    xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout"
    xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout"
    xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout"
    Version="1">
  <CustomTaskbarLayoutCollection PinListPlacement="Replace">
    <defaultlayout:TaskbarLayout>
      <taskbar:TaskbarPinList>
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" />
        <taskbar:DesktopApp DesktopApplicationLinkPath="%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" />
      </taskbar:TaskbarPinList>
    </defaultlayout:TaskbarLayout>
  </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
'@ | Set-Content -Path 'C:\ProgramData\Kitting\taskbar.xml' -Encoding UTF8

```

- `PinListPlacement="Replace"` … 既定のピン留めを消して、このリストだけにする

## 2. ポリシーでXMLを指定する(PC全体)

```powershell
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'
New-Item -Path $key -Force | Out-Null
Set-ItemProperty -Path $key -Name StartLayoutFile -Value 'C:\ProgramData\Kitting\taskbar.xml' -Type ExpandString
Set-ItemProperty -Path $key -Name LockedStartLayout -Value 1 -Type DWord

```

- 反映はサインアウト/サインイン後(または再起動後)
- `LockedStartLayout = 1` にするとユーザーがピン留めを変えられなくなる。変えさせたい場合は 0

## 元に戻す

```powershell
Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -Name StartLayoutFile, LockedStartLayout

```

## メモ

- HKLM への書き込みは管理者でないと「アクセス拒否」になる
- ADがあればグループポリシー(ユーザーの構成 > 管理用テンプレート > スタート メニューとタスク バー > スタートのレイアウト)で同じことを配れる
