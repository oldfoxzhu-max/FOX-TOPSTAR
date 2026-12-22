$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
Set-Location $env:RUNNER_TEMP
function Fetch([string]$url,[string]$to,[string]$expected){
  & curl.exe -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 12 --max-time 75 --retry 3 --retry-delay 2 -o $to $url
  if($LASTEXITCODE -ne 0){throw "download failed $to code $LASTEXITCODE"}
  if((Get-FileHash -Algorithm SHA256 $to).Hash -ne $expected){throw "digest mismatch $to"}
  Write-Host "AUDIT verified $to size=$((Get-Item $to).Length)"
}
function InstallApp($name,$url,$hash,$cmd){
  try {
    $path=Join-Path $PWD "$name-setup.exe"
    Fetch $url $path $hash
    $sign=Get-AuthenticodeSignature $path
    Write-Host "AUDIT $name publisher=$($sign.SignerCertificate.GetNameInfo('SimpleName',$false)) status=$($sign.Status)"
    $task=Start-Process -FilePath $path -ArgumentList $cmd -PassThru
    if($task.WaitForExit(42000)){Write-Host "AUDIT $name installer exit=$($task.ExitCode)"}else{Write-Host "AUDIT $name installer still running"}
  }catch{Write-Host "AUDIT $name blocked $($_.Exception.Message)"}
}
function Bridge($path,[string]$body){
  try{
    $v=Invoke-RestMethod -Uri "http://127.0.0.1:19380/$path" -Method Post -Headers @{Origin="http://127.0.0.1:19378";"X-Topstar-Studio"="51"} -ContentType "text/plain;charset=utf-8" -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec 28
    return ,$v
  }catch{Write-Host "AUDIT $path unavailable $($_.Exception.Message)";return $null}
}
function Locate($name){
  $x=Get-Process -Name $name -ErrorAction SilentlyContinue|Select-Object -First 1
  if($x.Path){return $x.Path}
  foreach($dir in @("$env:ProgramFiles\Tencent",([Environment]::GetFolderPath('ProgramFilesX86')+'\Tencent'),"$env:LOCALAPPDATA\Tencent","$env:APPDATA\Tencent","$env:RUNNER_TEMP\$name")){
    if(Test-Path $dir){$f=Get-ChildItem -LiteralPath $dir -Recurse -File -Filter "$name.exe" -ErrorAction SilentlyContinue|Select-Object -First 1
      if($f){return $f.FullName}}
  }
  return $null
}
function Soak($file) {
  $wav=Join-Path $PWD "OrbitEndurance.wav"
  $w=[IO.BinaryWriter]::new([IO.File]::Create($wav))
  $rate=22050;$length=340;$bytes=2*$rate*$length
  $w.Write([Text.Encoding]::ASCII.GetBytes('RIFF'));$w.Write([int](36+$bytes));$w.Write([Text.Encoding]::ASCII.GetBytes('WAVEfmt '));$w.Write([int]16);$w.Write([int16]1);$w.Write([int16]1);$w.Write([int]$rate);$w.Write([int]($rate*2));$w.Write([int16]2);$w.Write([int16]16);$w.Write([Text.Encoding]::ASCII.GetBytes('data'));$w.Write([int]$bytes)
  $pcm=[IO.MemoryStream]::new()
  $v=[IO.BinaryWriter]::new($pcm)
  for($i=0;$i -lt $rate;$i++){$v.Write([int16](2000*[Math]::Sin(6.283185*392*$i/$rate)))}
  $tone=$pcm.ToArray();$silent=[byte[]]::new($rate*2)
  for($i=0;$i -lt $length;$i++){
    if($i -in @(20,21,22,23,24,129,130,229,230,298,299,300,301)){$w.Write($silent)}else{$w.Write($tone)}
  }
  $w.Close()
  Start-Process -FilePath $file -ArgumentList ('"'+$wav+'"') -WorkingDirectory (Split-Path $file)
  $watch=[Diagnostics.Stopwatch]::StartNew()
  Start-Sleep -Seconds 5
  $total=0;$bad=0;$miss=0;$badlyric=0;$peak=0;$maxLine=0;$last=0;$sound=0;$frozen=0;$badly=0
  while($watch.Elapsed.TotalSeconds -lt 319){
    $s=Stage
    $a=Bridge studio status
    $ui=Bridge playerlist 2
    if($null -eq $ui){Start-Sleep -Milliseconds 170;$ui=Bridge playerlist 2}
    if($null -eq $ui){Start-Sleep -Milliseconds 160;$ui=Bridge playerlist 2}
    $real=$null
    foreach($row in $ui){
     if(($row -join ' ') -match '(\d+):(\d+)\s+05:40'){$real=60*[int]$matches[1]+[int]$matches[2]}
    }
    $t=$s.sec+[int]$s.play*([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()-$s.at)/1000
    $ly=[int](Marker $s)
    $total++
    if($a.Signal.App -eq 2 -and $a.Signal.Sound){$sound++}
    if($null -eq $real){$miss++}else{
      $delta=[math]::Abs($t-$real)
      $peak=[math]::Max([double]$peak,[double]$delta)
      if($delta -gt 1.8){$bad++}
      $ld=[math]::Abs($ly-$real)
      $maxLine=[math]::Max([double]$maxLine,[double]$ld)
      if($ly -lt 0 -or $ld -gt 2){$badlyric++}
    }
    if(!$s.play -or $s.r.title -ne 'OrbitEndurance' -or $s.dur -ne $length -or $t -le $last){$frozen++}
    if($total%15 -eq 1 -or $real -in @(21,23,25,299,300,301,303,306)){
     Write-Host "AUDIT SOAK sample=$total current=$([math]::Round($t,2)) player=$real phase=$($s.phase) sound=$($a.Signal.Sound) lyric=$ly dur=$($s.dur)"
    }
    if($total -eq 12 -and $miss -ge 12){Write-Host 'AUDIT no independent player times';break}
    $last=$t
    Start-Sleep -Milliseconds 1240
  }
  Write-Host "AUDIT SOAK END sample=$total missing=$miss sound=$sound falseStops=$frozen driftErrors=$bad maxDrift=$peak missingOrLateLyrics=$badlyric maxLineDistance=$maxLine elapsed=$last"
  $script:soakOK=($total -gt 100 -and $sound -gt 70 -and $last -gt 310 -and $miss -eq 0 -and $frozen -eq 0 -and $bad -eq 0 -and $badlyric -eq 0)
}

function CheckPlayer($name,$n){
  $file=Locate $name
  if(!$file){Write-Host "AUDIT $name executable not found";return}
  Write-Host "AUDIT $name actual version=$((Get-Item $file).VersionInfo.FileVersion)"
  if(!(Get-Process -Name $name -ErrorAction SilentlyContinue)){
    $null=Start-Process -FilePath $file -WorkingDirectory (Split-Path $file)
  }
  Start-Sleep -Seconds 8
  $apps=@(Get-Process -Name $name -ErrorAction SilentlyContinue)
  $wins=@($apps|Where-Object MainWindowHandle -ne 0)
  Write-Host "AUDIT $name processes=$($apps.Count) visible=$($wins.Count) responding=$($wins.Responding -join ',')"
  foreach($win in $wins){
    $e=[Windows.Automation.AutomationElement]::FromHandle($win.MainWindowHandle)
    if($null -eq $e){continue}
    $nodes=$e.FindAll([Windows.Automation.TreeScope]::Descendants,[Windows.Automation.Condition]::TrueCondition)
    $known=@();$count=0
    foreach($node in $nodes){
      if(++$count -gt 400){break}
      try{$s=$node.Current.Name;if($s -match '^(登录|立即登录|扫码登录|请登录|已点伴奏|我要点歌|打开本地歌曲|本地和下载|本地音乐|播放列表|K歌|播放|下一首|登录后使用|QQ登录|微信登录|搜索|同意|不同意|隐私保护提示|两只老虎)$'){$known+=$s}}catch{}
    }
    Write-Host "AUDIT $name UIA nodes=$($nodes.Count) recognized=$(($known|Select-Object -Unique) -join ',')"
  }
  ReadWindow $name
  $selected=Bridge source $n
  Write-Host "AUDIT studioHost=$(@(Get-Process -Name StudioHost -ErrorAction SilentlyContinue).Count) core=$(@(Get-Process -Name StudioCore -ErrorAction SilentlyContinue).Count)"
  Start-Sleep -Seconds 2
  $list=Bridge playerlist $n
  $scan=Bridge readscreen $n
  $timed=@($list|Where-Object { ($_ -join ' ') -match '[0-9]{1,2}:[0-9]{2}' })
  Write-Host "AUDIT $name rows with time=$($timed.Count)"
  Write-Host "AUDIT $name source=$($selected.active) waiting=$($selected.waiting) UIA rows=$($list.Count) OCR rows=$($scan.Count)"
  if($n -eq 2){
    foreach($song in @('OrbitAlpha','OrbitBeta')){
      $wav=Join-Path $PWD "$song.wav"
      $w=[IO.BinaryWriter]::new([IO.File]::Create($wav))
      $rate=22050;$bytes=2*$rate*50
      $w.Write([Text.Encoding]::ASCII.GetBytes('RIFF'));$w.Write([int](36+$bytes));$w.Write([Text.Encoding]::ASCII.GetBytes('WAVEfmt '));$w.Write([int]16);$w.Write([int16]1);$w.Write([int16]1);$w.Write([int]$rate);$w.Write([int]($rate*2));$w.Write([int16]2);$w.Write([int16]16);$w.Write([Text.Encoding]::ASCII.GetBytes('data'));$w.Write([int]$bytes)
      $hz=if($song -eq "OrbitAlpha"){440}else{330}
      for($i=0;$i -lt $rate*50;$i++){$w.Write([int16](2000*[Math]::Sin(6.283185*$hz*$i/$rate)))}
      $w.Close()
      Start-Process -FilePath $file -ArgumentList ('"'+$wav+'"') -WorkingDirectory (Split-Path $file)
      Start-Sleep -Seconds 5;Observe $n $song
      $t=Bridge playerclock 2
      Write-Host "AUDIT UIA elapsed=$($t.sec) duration=$($t.dur)"
    }
    $qqpid=(Get-Process -Name QQMusic|Where-Object MainWindowHandle -ne 0|Select-Object -First 1).Id
    & .\qq.exe $qqpid scan
    $pre=Stage
    $can=Media 8 $pre.r.title
    Write-Host "AUDIT real QQ remote seek flag=$($can.seekable)"
    foreach($action in @("Pause","Resume","Seek","Rewind")){
      $s=Stage
      $m=switch($action){
        'Pause' { Media 1 $s.r.title 2 }
        'Resume' { Media 1 $s.r.title 1 }
        'Seek' { & .\qq.exe $qqpid 0.66 | Out-Host;[pscustomobject]@{status=$LASTEXITCODE} }
        'Rewind' { & .\qq.exe $qqpid 0.12 | Out-Host;[pscustomobject]@{status=$LASTEXITCODE} }
      }
      Start-Sleep -Milliseconds 2600
      $s=Stage
      $time=$s.sec + [int]$s.play*([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()-$s.at)/1000
      $state=Media 8 $s.r.title
      $t=Bridge playerlist 2
      if($null -eq $t){Start-Sleep -Milliseconds 200;$t=Bridge playerlist 2}
      $raw=$null
      foreach($row in $t){if(($row -join ' ') -match '(\d+):(\d+)\s+00:50'){$raw=60*[int]$matches[1]+[int]$matches[2]}}
      Write-Host "AUDIT CONTROL action=$action status=$($m.status) ui=$raw elapsed=$time phase=$($s.phase) duration=$($s.dur) lyric=$(Marker $s) SMTCms=$($state.time) state=$($state.playing)"
      if($action -in @('Seek','Rewind')){
       Start-Sleep -Milliseconds 1650
       $fresh=Stage
       $played=$fresh.sec + [int]$fresh.play*([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()-$fresh.at)/1000
       $ref=Media 8 $fresh.r.title
       Write-Host "AUDIT CONTROL live $action 4250ms stage=$played lyric=$(Marker $fresh) realSMTC=$($ref.time)"
      }
      if($action -eq 'Pause'){
        Start-Sleep -Milliseconds 1200
        $late=Stage
        Write-Host "AUDIT HOLD after=3800 stage=$($late.phase) sec=$($late.sec) playing=$($late.play)"
      }
      if((($action -in @("Seek","Rewind") -and $m.status -eq 0) -or ($action -in @("Pause","Resume") -and $m.status -eq 1)) -and $null -ne $raw -and [Math]::Abs($raw-$time) -lt 1.8 -and [Math]::Abs($raw-[int](Marker $s)) -le 2 -and $s.play -eq ($action -ne 'Pause') -and ($action -ne 'Seek' -or $raw -ge 33) -and ($action -ne 'Rewind' -or ($raw -ge 6 -and $raw -lt 12))){$script:passedControls++}
    }
    $ch=Bridge playpick '{"source":2,"title":"OrbitAlpha","artist":""}'
    Write-Host "AUDIT QQMusic requested OrbitAlpha result=$($ch.result)"
    Start-Sleep -Seconds 3;Observe $n "OrbitAlpha"
    NextQQ
    Start-Sleep -Seconds 4;Observe $n "OrbitAlpha"
    $after=Stage
    $script:nextOK=($after.play -and $after.r.title -eq 'OrbitAlpha')
    Write-Host "AUDIT NEXT confirmed=$script:nextOK"
    ReadWindow $name
    Soak $file
  }else{
    $ch=Bridge playpick '{"source":4,"title":"两只老虎","artist":""}'
    Write-Host "AUDIT WeSing requested title result=$($ch.result)"
    Start-Sleep -Seconds 4;Observe $n "两只老虎";ReadWindow $name
  }
}
function Label([string]$s) {
  if(!$s){return 'empty'}
  if($s -like '*OrbitAlpha*'){return 'A'}
  if($s -like '*OrbitBeta*'){return 'B'}
  if($s -like '*两只老虎*'){return 'K'}
  return 'other'
}
function Marker($s){
 if($s.ly.text -match '^Orbit(Alpha|Beta|Endurance):([0-9]+)$'){return $matches[2]}
 return -1
}
function Stage {
  try{
    return Invoke-RestMethod "http://127.0.0.1:19378/sync?after=0" -Headers @{Origin='http://127.0.0.1:19378'} -TimeoutSec 3
  }catch{return $null}
}
function Media($cmd,$title,$value=0){
  if(!$title){return $null}
  try{
    $body=[Text.Encoding]::UTF8.GetBytes("$cmd|2|$value|$title")
    return Invoke-RestMethod "http://127.0.0.1:19379/control" -Headers @{Origin='http://127.0.0.1:19378';'X-Topstar-Media'='5'} -ContentType 'text/plain;charset=UTF-8' -Method Post -Body $body -TimeoutSec 6
  }catch{return $null}
}
function NextQQ {
  $s=Stage
  $playing=Bridge studio status
  $target=$s.r.title
  $via='stage'
  if(!$s -or $s.r.noMusic -or !$target){
    $target=$playing.Signal.Title;$via='system'
    if(!$target){$target=(Invoke-RestMethod 'http://127.0.0.1:9863/api/query/track').title;$via='nowplaying'}
  }
  $t=Media 8 $target
  $m=Media 2 $target
  Write-Host "AUDIT QQMusic NEXT via=$via title=$(Label $target) priorTimeMs=$($t.time) duration=$($t.duration) status=$($m.status) app=$($m.app)"
}

function Observe($n,$title){
  1..3|ForEach-Object {
    $a=Bridge studio status
    try{
      $track=Invoke-RestMethod 'http://127.0.0.1:9863/api/query/track' -TimeoutSec 3
      $progress=Invoke-RestMethod 'http://127.0.0.1:9863/api/query/progress' -TimeoutSec 3
      $player=Invoke-RestMethod 'http://127.0.0.1:9863/api/query/player' -TimeoutSec 3
      $ok=($track.title -eq $title -or $track.title -eq "$title.wav")
      $s=Stage
      $t=Media 8 $s.r.title
      if($s){$elapsed=($s.sec + [int]$s.play*([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()-$s.at)/1000)}else{$elapsed=0}
      Write-Host "AUDIT compares requested=$(Label $title) Windows=$(Label $a.Signal.Title) NP=$(Label $track.title) stage=$(Label $s.r.title) onAir=$($s.play) pos=$([math]::Round($elapsed,2)) dur=$($s.dur) lyric=$(Marker $s) phase=$($s.phase) noSong=$($s.r.noMusic) timeline=$($t.time) timelineDur=$($t.duration)"
      Write-Host "AUDIT observe platform=$($a.Platform) audioApp=$($a.Signal.App) sound=$($a.Signal.Sound) systemTitleMatch=$($a.Signal.Title -eq $title) trackMatch=$ok hasSong=$($player.hasSong) paused=$($player.isPaused) progressMs=$($progress.progress)"
    }catch{Write-Host "AUDIT Now Playing not available $($_.Exception.Message)"}
    Start-Sleep -Milliseconds 1100
  }
}
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public class SummarizeWindow {
 [DllImport("user32.dll")] static extern bool EnumWindows(Callback f, IntPtr state);
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr win);
 [DllImport("user32.dll")] static extern bool IsIconic(IntPtr win);
 [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr win,out int pid);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr win,StringBuilder text,int count);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr win,StringBuilder text,int count);
 [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr win, out Rect rect);
 struct Rect { public int l,t,r,b; }
 delegate bool Callback(IntPtr h,IntPtr unused);
 public static void Check(int proc) {
  EnumWindows(delegate (IntPtr h,IntPtr _){
   int pid;GetWindowThreadProcessId(h,out pid);
   if(pid!=proc||!IsWindowVisible(h))return true;
   Rect r;GetWindowRect(h,out r);if(r.r-r.l<80)return true;
   var txt=new StringBuilder(512);var cls=new StringBuilder(128);GetWindowText(h,txt,512);GetClassName(h,cls,128);
   string value=txt.ToString();
   string label="other";
   foreach(string k in new[]{"登录","网络","隐私","用户协议","QQ音乐","全民K歌","OrbitAlpha","OrbitBeta","提示","选择","设置","升级","更新","授权","通知","错误","服务协议","WeSing","QQMusic","验证"})if(value.Contains(k)){label=k;break;}
   Console.WriteLine("AUDIT window class={0} size={1}x{2} titleTag={3} minimized={4}",cls.ToString(),r.r-r.l,r.b-r.t,label,IsIconic(h));
   return true;
  },IntPtr.Zero);
 }
}
'@
function ReadWindow($name){
  foreach($proc in @(Get-Process -Name $name -ErrorAction SilentlyContinue)){
    [SummarizeWindow]::Check($proc.Id)
  }
  try {
    $env:TOPSTAR_READER_PLAYER=if($name -eq 'QQMusic'){'2'}else{'4'}
    $text= & powershell.exe -NoProfile -NonInteractive -File "$env:GITHUB_WORKSPACE\tests\read.ps1"
    $frame=($text -join '') | ConvertFrom-Json
    $words=($frame.Words.S -join '')
    $matched=@()
    foreach($term in @('同意','隐私','登录','扫码','网络错误','已点伴奏','我要点歌','开唱','搜索','播放列表','本地音乐','账号','错误','访问','未找到','更新','OrbitAlpha','OrbitBeta','登录后','立即体验','手机号','确定','微信','安全验证','继续使用','歌单','用户协议')){
      if($words.Contains($term)){$matched+=$term}
    }
    Write-Host "AUDIT $name frame=$($frame.Width)x$($frame.Height) shades=$($frame.Shades) words=$($frame.Words.Count) recognized=$($matched -join ',')"
  }catch{Write-Host "AUDIT OCR check unavailable $($_.Exception.Message)"}
}

$script:passedControls=0;$script:soakOK=$false
Write-Host "AUDIT OS=$((Get-CimInstance Win32_OperatingSystem).Caption) session=$((Get-Process -Id $PID).SessionId)"
try{Start-Service AudioEndpointBuilder;Start-Service AudioSrv}catch{Write-Host "AUDIT audio service $($_.Exception.Message)"}
# Test only inside this disposable Windows VM. No changes to any trust store.
try {
  $uri='https://download.vb-audio.com/Download_CABLE/VBCABLE_Driver_Pack46.zip'
  curl.exe -fsSL --proto '=https' --proto-redir '=https' --max-time 30 -o Cable.zip $uri
  if($LASTEXITCODE -ne 0){throw "audio download unavailable"}
  Expand-Archive Cable.zip -DestinationPath Cable
  $setup=Get-ChildItem .\Cable -Recurse -Filter VBCABLE_Setup_x64.exe|Select-Object -First 1
  $auth=Get-AuthenticodeSignature -FilePath $setup.FullName
  $subject=$auth.SignerCertificate.GetNameInfo('SimpleName',$false)
  Write-Host "AUDIT playback endpoint installer publisher=$subject signature=$($auth.Status)"
  if($auth.Status -ne 'Valid' -or $subject -notmatch 'VB[ -]?Audio|Vincent Burel|BUREL Vincent'){throw 'unverified audio setup'}
  $driver=Start-Process -FilePath $setup.FullName -ArgumentList '-i -h' -WorkingDirectory $setup.DirectoryName -PassThru
  if($driver.WaitForExit(24000)){Write-Host "AUDIT audio setup exit=$($driver.ExitCode)"}else{Write-Host 'AUDIT audio setup is waiting'}
  Start-Sleep -Seconds 4
  Get-PnpDevice -Class AudioEndpoint -PresentOnly -ErrorAction SilentlyContinue|ForEach-Object {Write-Host "AUDIT endpoint=$($_.FriendlyName) state=$($_.Status)"}
}catch{Write-Host "AUDIT output unavailable $($_.Exception.Message)"}

Write-Host "AUDIT active sound hardware=$(@(Get-CimInstance Win32_SoundDevice).Count) endpoints=$(@(Get-PnpDevice -Class AudioEndpoint -PresentOnly -ErrorAction SilentlyContinue).Count)"
try{
  Fetch 'https://github.com/oldfoxzhu-max/FOX-TOPSTAR/releases/download/studio-v5.6.0/TOPSTAR_Studio_5.6.0.exe' 'Studio.exe' 'ea601daa10d0220510235e00d50db89c6cf852685fdff63b833aaf85d7163b5c'
  & python "$env:GITHUB_WORKSPACE\tests\rebuild.py" Studio.exe '86ce801ebef46121f34ffc218b35f7694361e19b4a51a4bc477801833dda3fb7'
  if($LASTEXITCODE -ne 0){throw "Build validation failed"}
  # Create a local library in the throwaway test account *before* opening Studio.
  $dir="$env:LOCALAPPDATA\TOPSTAR\Studio51\Profiles"
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $songs=@()
  foreach($item in @("OrbitAlpha","OrbitBeta","OrbitEndurance")){
    $lrc=((0..400)|ForEach-Object{ "[{0:00}:{1:00}.00]{2}:{3}" -f [int][Math]::Floor($_/60),($_%60),$item,$_ }) -join "`n"
    $songs+=@{title=$item;artist="";localLrc57=$lrc}
  }
  $profile=@{format="TOPSTAR-PROFILE-1";values=@{songs=$songs;settings=@{showLyrics=$true;adjust=0}};looks=@()}
  [IO.File]::WriteAllText("$dir\current.json",($profile|ConvertTo-Json -Compress -Depth 7),[Text.UTF8Encoding]::new($false))
  $studio=Start-Process -FilePath (Resolve-Path 'Studio.exe') -PassThru
}catch{throw "Studio failed $($_.Exception.Message)"}

InstallApp WeSing 'https://d3g.qq.com/musicapp/kge/17174/WeSing_V1_WIN_KG_2.21.170_0319_GW_D.exe' 'D292FCBC8B04D7439600C84C03D25048827D714A21FDDA5F243BC80D48FFD423' ('/s -d="'+$PWD+'\WeSing"')
$vs=& "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
Copy-Item "$env:GITHUB_WORKSPACE\tests\qq.cpp" .
@("call `"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul","cl.exe /utf-8 /nologo /EHsc qq.cpp ole32.lib oleaut32.lib user32.lib uuid.lib")|Set-Content -Encoding ascii build.cmd
& .\build.cmd
if(!(Test-Path '.\qq.exe')){throw "Build of control inspection helper failed"}
InstallApp QQMusic 'https://c.y.qq.com/cgi-bin/file_redirect.fcg?bid=dldir&file=ecosfile%2Fmusic_clntupate%2Fpc%2Fother%2FQQMusic_Setup_2222.exe&sign=1-b8b7717ca56925682c96630879508d7f0868b3ee8999d33a7db7e19299adf01b-69eb199f' 'FB0EF24D347AFF281722E68139727DAE548804907040AC0B17B17C562F2599F1' ('silence=1 runafterinstall=no installdir="'+$PWD+'\QQMusic"')
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$initial=Bridge studio status
Write-Host "AUDIT Studio state=$($initial.State) NP=$($initial.Version)"
foreach($app in @("WeSing","QQMusic")){
  try{if($app -eq "WeSing"){CheckPlayer $app 4}else{CheckPlayer $app 2}}catch{Write-Host "AUDIT $app test interrupted $($_.Exception.Message) at $($_.InvocationInfo.ScriptLineNumber)"}
}
Write-Host "AUDIT completed verifiedTransport=$script:passedControls endurance=$script:soakOK. Both signed-in clients must be verified independently. No release action."

if(!$script:soakOK -or $script:passedControls -ne 4 -or !$script:nextOK){throw 'QQ playback checks incomplete'}
exit 0
