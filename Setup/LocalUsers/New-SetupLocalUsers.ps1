<#
.SYNOPSIS
    キッティング用: ローカルの管理者ユーザーと使用者ユーザーを作成し、設定ユーザーを削除する。

.EXAMPLE
    .\New-SetupLocalUsers.ps1 -AdminName kanri -UserName tanaka -UserFullName "田中 太郎"

.EXAMPLE
    .\New-SetupLocalUsers.ps1 -AdminName kanri -UserName tanaka -RemoveUser "設定ユーザー"

.NOTES
    管理者として開いたPowerShellで実行すること。
    -RemoveUser を使う場合は、削除するユーザー以外でログオンして実行すること。
    パスワードは実行時に入力する(スクリプトに書かない)。
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$AdminName,
    [string]$AdminFullName = '管理者',
    [Parameter(Mandatory)][string]$UserName,
    [string]$UserFullName = '',
    [string]$RemoveUser = ''
)

$ErrorActionPreference = 'Stop'

# グループはSIDで指定(OSの言語に関係なく動く)
$SID_ADMINISTRATORS = 'S-1-5-32-544'
$SID_USERS          = 'S-1-5-32-545'

# 管理者として実行されているか確認
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error 'PowerShellを「管理者として実行」で開き直してください。'
}

function New-SetupUser {
    param(
        [string]$Name,
        [string]$FullName,
        [string]$GroupSid,
        [switch]$PasswordNeverExpires
    )
    if (Get-LocalUser -Name $Name -ErrorAction SilentlyContinue) {
        Write-Host "[SKIP] $Name は既に存在します" -ForegroundColor Yellow
        return
    }
    $pw = Read-Host "$Name のパスワード" -AsSecureString
    if ($PSCmdlet.ShouldProcess($Name, 'ローカルユーザーを作成')) {
        $params = @{ Name = $Name; Password = $pw; FullName = $FullName }
        if ($PasswordNeverExpires) { $params.PasswordNeverExpires = $true }
        New-LocalUser @params | Out-Null
        Add-LocalGroupMember -SID $GroupSid -Member $Name
        Write-Host "[OK] $Name を作成しました" -ForegroundColor Green
    }
}

# 1. 管理者ユーザー(パスワード無期限)
New-SetupUser -Name $AdminName -FullName $AdminFullName -GroupSid $SID_ADMINISTRATORS -PasswordNeverExpires

# 2. 使用者ユーザー(標準ユーザー)
New-SetupUser -Name $UserName -FullName $UserFullName -GroupSid $SID_USERS

# 3. 設定ユーザーの削除(指定したときだけ)
if ($RemoveUser) {
    if ($RemoveUser -eq $env:USERNAME) {
        Write-Error "ログオン中のユーザー($RemoveUser)は削除できません。別のユーザーでログオンして実行してください。"
    }
    if (Get-LocalUser -Name $RemoveUser -ErrorAction SilentlyContinue) {
        $sid = (Get-LocalUser -Name $RemoveUser).SID.Value
        if ($PSCmdlet.ShouldProcess($RemoveUser, 'ユーザーとプロファイルを削除')) {
            Remove-LocalUser -Name $RemoveUser
            # C:\Users 配下に残るプロファイルフォルダも削除
            Get-CimInstance Win32_UserProfile | Where-Object SID -eq $sid | Remove-CimInstance
            Write-Host "[OK] $RemoveUser を削除しました" -ForegroundColor Green
        }
    } else {
        Write-Host "[SKIP] $RemoveUser は存在しません" -ForegroundColor Yellow
    }
}

# 4. 確認
Write-Host "`n--- ローカルユーザー ---"
Get-LocalUser | Format-Table Name, FullName, Enabled, PasswordExpires -AutoSize
Write-Host "--- Administrators グループ ---"
Get-LocalGroupMember -SID $SID_ADMINISTRATORS | Format-Table Name, PrincipalSource -AutoSize
