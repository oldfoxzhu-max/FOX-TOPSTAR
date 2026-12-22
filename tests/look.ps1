param([string]$action="Read")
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

Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes,WindowsBase
$root=[Windows.Automation.AutomationElement]::FromHandle($target)
$nodes=$root.FindAll([Windows.Automation.TreeScope]::Descendants,[Windows.Automation.Condition]::TrueCondition)
Write-Host "AUDIT UIA tree count=$($nodes.Count)"
foreach($node in $nodes){
 try{
  $c=$node.Current
  if($c.IsOffscreen -or $c.IsPassword){continue}
  $y=[int]($c.BoundingRectangle.Top-$root.Current.BoundingRectangle.Top)
  $x=[int]($c.BoundingRectangle.Left-$root.Current.BoundingRectangle.Left)
  $w=[int]$c.BoundingRectangle.Width
  $h=[int]$c.BoundingRectangle.Height
  if($y -lt ($root.Current.BoundingRectangle.Height-100) -and $c.Name -notmatch 'Orbit|暂停|上一首|下一首|进度|播放列表'){continue}
  $safe=([string]$c.Name) -replace '[^A-Za-z0-9:：/ .()上下首一曲播放暂停继续进度列表音量歌快慢本地单循环模式顺序随机开关查看已点伴奏-]','x'
  if($action -eq 'Read'){Write-Host "AUDIT ui $x,$y ${w}x${h} $($c.ControlType.ProgrammaticName) $safe $($node.GetSupportedPatterns().ProgrammaticName -join ',')";continue}
  if($y -lt $height-100){continue}
  if(($action -eq 'Pause' -and $c.Name -match '^暂停') -or ($action -eq 'Resume' -and $c.Name -match '^播放($|[ (（])')){
   $node.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
   Write-Host "AUDIT invoked $action"
   break
  }
  if($action -in @('Seek','Rewind') -and $w -gt $width*.3 -and $h -lt 50 -and $c.ControlType.ProgrammaticName -eq 'ControlType.Slider'){
    $slider=$node.GetCurrentPattern([Windows.Automation.RangeValuePattern]::Pattern)
    $ratio=if($action -eq 'Seek'){0.65}else{0.14}
    $slider.SetValue($slider.Current.Minimum+$ratio*($slider.Current.Maximum-$slider.Current.Minimum))
    Write-Host "AUDIT adjusted $action"
    break
  }
 }catch{Write-Host "AUDIT UIA unavailable $($_.Exception.GetType().Name)"}
}