<#
.SYNOPSIS
    コマンド一覧の README.md を、PowerShell 5.1 でも読みやすいテキスト(CommandList.txt)に変換する。
.EXAMPLE
    .\ConvertTo-CommandListText.ps1 -In README.md -Out CommandList.txt
.NOTES
    見出しは「■」と横線、箇条書きは「・」、コードは ┌── と └── で挟む(字下げしない。
    here-string の '@ が行頭でなくなると貼り付けても動かないため)。
    リンクは文字だけ残し、** とインラインコードのバッククォートは取る。
#>
param(
    [string]$In  = (Join-Path $PSScriptRoot 'README.md'),
    [string]$Out = (Join-Path $PSScriptRoot 'CommandList.txt')
)

$lines  = [IO.File]::ReadAllText($In, [Text.Encoding]::UTF8) -split "`n"
$sb     = New-Object Text.StringBuilder
$inCode = $false

function Clean([string]$s) {
    $s = [regex]::Replace($s, '\[([^\]]+)\]\(#[^)]*\)', '「$1」')   # 節へのリンク
    $s = [regex]::Replace($s, '\[([^\]]+)\]\([^)]*\)', '$1')        # その他のリンク
    $s = $s -replace '\*\*', ''
    $s = $s.Replace('「`」', [string][char]0xE000)                  # バッククォートそのものの説明は残す
    $s = [regex]::Replace($s, '`([^`]+)`', '$1')
    $s = $s.Replace([string][char]0xE000, '「`」')
    return $s
}

function Add-Line([string]$s) { [void]$sb.AppendLine($s) }

foreach ($l in $lines) {
    $l = $l.TrimEnd("`r")

    if ($l -match '^```') {
        $inCode = -not $inCode
        if ($inCode) { Add-Line ('┌' + ('─' * 40)) } else { Add-Line ('└' + ('─' * 40)) }
        continue
    }
    if ($inCode) { Add-Line $l; continue }
    if ($l -eq '---') { continue }

    if ($l -match '^# (.+)') {
        Add-Line $Matches[1]
        Add-Line ('=' * 60)
        Add-Line 'PowerShell 5.1 でも読みやすいよう、README.md を記号なしのテキストにしたもの。'
        Add-Line 'コードは ┌── と └── の間に書いてある(そのままコピーして貼り付けられる)。'
        Add-Line ''
        Add-Line '取得するコマンド:'
        Add-Line 'irm https://github.com/ToolShed47F/GeneralTools/raw/main/PowerShell/CommandList/CommandList.txt'
        continue
    }
    if ($l -match '^## (.+)') {
        Add-Line ''
        Add-Line ('■ ' + (Clean $Matches[1]))
        Add-Line ('-' * 60)
        continue
    }
    if ($l -match '^\|') {
        $cells = ($l.Trim('|') -split '\|') | ForEach-Object { (Clean $_).Trim() }
        if ($cells[0] -match '^-+$' -or $cells[0] -eq '') { continue }   # 区切り行と見出し行
        Add-Line ('  ' + ($cells -join ' : '))
        continue
    }
    if ($l -match '^(\s*)- (.*)') { Add-Line ($Matches[1] + '・' + (Clean $Matches[2])); continue }

    Add-Line (Clean $l)
}

$text = ($sb.ToString() -replace "\r\n", "`n") -replace "\n{3,}", "`n`n"
[IO.File]::WriteAllText($Out, $text.TrimEnd() + "`n", (New-Object Text.UTF8Encoding $false))
