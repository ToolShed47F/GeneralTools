<#
.SYNOPSIS
  PowerShell から MS-IME のユーザー辞書に単語を登録・削除する関数集

.DESCRIPTION
  MS-IME の COM インターフェース(IFEDictionary)を使い、辞書ツールを開かずに
  単語登録できるようにする。ドットソースで読み込むと次の関数が使える。

    Add-ImeWord     単語を登録する
    Remove-ImeWord  単語を削除する
    Test-ImeWord    単語が登録済みか確認する
    Get-ImePos      品詞の一覧を表示する

.EXAMPLE
  . .\ImeWord.ps1
  Add-ImeWord くろーど Claude
  Add-ImeWord めあど example@example.com 短縮よみ
  Remove-ImeWord くろーど Claude

.NOTES
  Windows PowerShell 5.1 で実行すること(PowerShell 7 では COM 呼び出しが失敗することがある)。
  このファイルは UTF-8(BOM付き)で保存すること。BOM がないと日本語が文字化けして構文エラーになる。
#>

if (-not ('MsIme.Dict' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace MsIme {
  // msime.h の構造体は 1 バイト境界で詰めて並んでいるため Pack = 1
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode, Pack = 1)]
  public struct IMEWRD {
    [MarshalAs(UnmanagedType.LPWStr)] public string pwchReading;
    [MarshalAs(UnmanagedType.LPWStr)] public string pwchDisplay;
    public ushort nPos1;
    public ushort nPos2;
    public uint rgulAttrs0;
    public uint rgulAttrs1;
    public int cbComment;
    public int uct;
    public IntPtr pvComment;
  }

  // 使うのは Open / Close / GetPosTable / ExistWord / RegisterWord のみ。
  // 他のメソッドは vtable の順番を合わせるためだけに定義している。
  [ComImport, Guid("019F7153-E6DB-11d0-83C3-00C04FDDB82E"),
   InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  public interface IFEDictionary {
    [PreserveSig] int Open([MarshalAs(UnmanagedType.LPStr)] string pchDictPath, IntPtr pshf);
    [PreserveSig] int Close();
    [PreserveSig] int GetHeader(IntPtr a, IntPtr b, IntPtr c, IntPtr d);
    [PreserveSig] int DisplayProperty(IntPtr hwnd);
    [PreserveSig] int GetPosTable(out IntPtr prgPosTbl, out int pcPosTbl);
    [PreserveSig] int GetWords(IntPtr a, IntPtr b, IntPtr c, uint d, uint e, uint f, IntPtr g, uint h, IntPtr i);
    [PreserveSig] int NextWords(IntPtr a, uint b, IntPtr c);
    [PreserveSig] int Create(IntPtr a, IntPtr b);
    [PreserveSig] int SetHeader(IntPtr a);
    [PreserveSig] int ExistWord(ref IMEWRD pwrd);
    [PreserveSig] int ExistDependency(IntPtr a);
    [PreserveSig] int RegisterWord(int reg, ref IMEWRD pwrd);
  }

  public static class Dict {
    static IFEDictionary OpenDict(out object raw) {
      Type t = Type.GetTypeFromProgID("MSIME.Japan");
      if (t == null) throw new Exception("MSIME.Japan not found");
      raw = Activator.CreateInstance(t);
      IFEDictionary d = (IFEDictionary)raw;
      int hr = d.Open(null, IntPtr.Zero);  // null = 既定のユーザー辞書
      if (hr < 0) throw new Exception(String.Format("Open failed: 0x{0:X8}", hr));
      return d;
    }

    static IMEWRD MakeWord(string reading, string display, int pos) {
      IMEWRD w = new IMEWRD();
      w.pwchReading = reading;
      w.pwchDisplay = display;
      w.nPos1 = (ushort)pos;
      return w;
    }

    // reg: 0 = 登録 (IFED_REG_HEAD), 2 = 削除 (IFED_REG_DEL)
    public static int Register(string reading, string display, int pos, int reg) {
      object raw;
      IFEDictionary d = OpenDict(out raw);
      try {
        IMEWRD w = MakeWord(reading, display, pos);
        return d.RegisterWord(reg, ref w);
      } finally { d.Close(); Marshal.ReleaseComObject(raw); }
    }

    public static int Exist(string reading, string display, int pos) {
      object raw;
      IFEDictionary d = OpenDict(out raw);
      try {
        IMEWRD w = MakeWord(reading, display, pos);
        return d.ExistWord(ref w);
      } finally { d.Close(); Marshal.ReleaseComObject(raw); }
    }

    // POSTBL { WORD nPos; BYTE *szName; } が Pack = 1 で並んだ配列を読む
    public static string[] PosTable() {
      object raw;
      IFEDictionary d = OpenDict(out raw);
      try {
        IntPtr p; int n;
        int hr = d.GetPosTable(out p, out n);
        if (hr < 0) throw new Exception(String.Format("GetPosTable failed: 0x{0:X8}", hr));
        int stride = 2 + IntPtr.Size;
        List<string> list = new List<string>();
        for (int i = 0; i < n; i++) {
          IntPtr e = new IntPtr(p.ToInt64() + (long)i * stride);
          int code = (ushort)Marshal.ReadInt16(e);
          string name = Marshal.PtrToStringAnsi(Marshal.ReadIntPtr(e, 2));
          list.Add(code + "\t" + name);
        }
        return list.ToArray();
      } finally { d.Close(); Marshal.ReleaseComObject(raw); }
    }
  }
}
'@
}

function Get-ImePos {
    [MsIme.Dict]::PosTable() | ForEach-Object {
        $c, $n = $_ -split "`t", 2
        [pscustomobject]@{ Code = [int]$c; Name = $n }
    }
}

function Resolve-ImePos([string]$Pos) {
    if ($Pos -match '^\d+$') { return [int]$Pos }
    $hit = Get-ImePos | Where-Object Name -eq $Pos | Select-Object -First 1
    if (-not $hit) { throw "品詞 '$Pos' が見つかりません。Get-ImePos で一覧を確認してください。" }
    $hit.Code
}

function Add-ImeWord {
    param([Parameter(Mandatory)][string]$Reading,
          [Parameter(Mandatory)][string]$Word,
          [string]$Pos = '名詞')
    $hr = [MsIme.Dict]::Register($Reading, $Word, (Resolve-ImePos $Pos), 0)
    if ($hr -ge 0) { "登録しました: $Reading → $Word ($Pos)" }
    else { Write-Error ("登録失敗: 0x{0:X8}" -f $hr) }
}

function Remove-ImeWord {
    param([Parameter(Mandatory)][string]$Reading,
          [Parameter(Mandatory)][string]$Word,
          [string]$Pos = '名詞')
    $hr = [MsIme.Dict]::Register($Reading, $Word, (Resolve-ImePos $Pos), 2)
    if ($hr -ge 0) { "削除しました: $Reading → $Word" }
    else { Write-Error ("削除失敗: 0x{0:X8}" -f $hr) }
}

function Test-ImeWord {
    param([Parameter(Mandatory)][string]$Reading,
          [Parameter(Mandatory)][string]$Word,
          [string]$Pos = '名詞')
    [MsIme.Dict]::Exist($Reading, $Word, (Resolve-ImePos $Pos)) -eq 0
}
