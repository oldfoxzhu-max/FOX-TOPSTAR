$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null=[Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
$null=[Windows.Media.Ocr.OcrResult,Windows.Foundation,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.BitmapDecoder,Windows.Foundation,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.SoftwareBitmap,Windows.Foundation,ContentType=WindowsRuntime]
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class PlayerFrame54{
 delegate bool Callback(IntPtr h,IntPtr state);
 [DllImport("user32.dll")] static extern bool EnumWindows(Callback f, IntPtr state);
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr win);
 [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr win,out int pid);
 public static IntPtr Best(int proc) {
  IntPtr best=IntPtr.Zero;
  int size=0;
  EnumWindows(delegate (IntPtr h,IntPtr _){
   int pid;GetWindowThreadProcessId(h,out pid);
   if(pid!=proc||!IsWindowVisible(h)||IsIconic(h))return true;
   System.Drawing.Rectangle r;GetWindowRect(h,out r);
   int a=(r.Width-r.X)*(r.Height-r.Y);
   if (a>size){size=a;best=h;}
   return true;
  },IntPtr.Zero);
  return best;
 }
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out System.Drawing.Rectangle rect);
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h,IntPtr dc,uint flags);
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
'@ -ReferencedAssemblies System.Drawing
$null=[PlayerFrame54]::SetProcessDPIAware()
$names=@('','cloudmusic,cloudmusic64,orpheus','qqmusic,qqmusicplayer','kugou,kgmusic','wesing,qmkg,qmkge,qqkge,wesingplayer','soda,sodamusic,qishui,sodamusicplayer')
$names=$names[[int]$env:TOPSTAR_READER_PLAYER].Split(',')
$largest=0
foreach($pr in (Get-Process -Name $names -ErrorAction SilentlyContinue)){
 $hw=[PlayerFrame54]::Best($pr.Id)
 if($hw -eq 0 -or [PlayerFrame54]::IsIconic($hw)){continue}
 $rect=New-Object System.Drawing.Rectangle
 if(![PlayerFrame54]::GetWindowRect($hw,[ref]$rect)){continue}
 $w=$rect.Width-$rect.X;$h=$rect.Height-$rect.Y
 if($w*$h -gt $largest -and $w -ge 340 -and $h -ge 240 -and $w -le 4096 -and $h -le 4096){
  $largest=$w*$h;$target=$hw;$width=$w;$height=$h;$proc=$pr
 }
}
if(!$largest){'{}';exit}
$engine=[Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
if(!$engine){throw 'OCR unavailable'}
$bmp=New-Object System.Drawing.Bitmap($width,$height)
$g=[Drawing.Graphics]::FromImage($bmp)
$dc=$g.GetHdc()
try{
 $proc.Refresh()
 if([PlayerFrame54]::Best($proc.Id) -ne $target -or ![PlayerFrame54]::PrintWindow($target,$dc,2)){throw 'unavailable'}
}finally{$g.ReleaseHdc($dc);$g.Dispose()}
$colors=@{}
for($j=0;$j -lt $width;$j+=8){for($k=0;$k -lt $height;$k+=8){$colors[$bmp.GetPixel($j,$k).ToArgb()]=1}}
$mem=[IO.MemoryStream]::new()
$bmp.Save($mem,[Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
$cmd=New-Object Diagnostics.ProcessStartInfo
$cmd.FileName='python.exe'
$cmd.Arguments='"'+$env:GITHUB_WORKSPACE+'\tests\labels.py"'
$cmd.UseShellExecute=$false
$cmd.RedirectStandardInput=$true
$env:PYTHONIOENCODING='utf-8'
$p=[Diagnostics.Process]::Start($cmd)
$mem.Position=0
$p.StandardInput.WriteLine([Convert]::ToBase64String($mem.ToArray()))
$p.StandardInput.Close()
$mem.Dispose()
$p.WaitForExit()
if($p.ExitCode -ne 0){throw 'Local text recognition unavailable'}