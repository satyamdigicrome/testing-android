$env:JAVA_HOME = 'C:\Satyam\Android\jdk-17'
$env:ANDROID_HOME = 'C:\Satyam\dev\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:GRADLE_USER_HOME = 'C:\Satyam\dev\gradle-home'
$env:PUB_CACHE = 'C:\Satyam\dev\pub-cache'
$env:JAVA_TOOL_OPTIONS = '-Djava.net.preferIPv4Stack=true'
$env:GRADLE_OPTS = '"-Dorg.gradle.jvmargs=-Xmx2G -XX:MaxMetaspaceSize=768m -XX:ReservedCodeCacheSize=192m -Dfile.encoding=UTF-8" -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false -Dkotlin.compiler.execution.strategy=in-process -Xmx128m'
$sp = 'C:\Users\Admin\AppData\Local\Temp\claude\s\795534853388\scratchpad'
$repo = 'C:\Satyam\Satyam\android_code\mobile-hywork'
$apk = "$repo\build\app\outputs\flutter-apk\app-release.apk"
$start = Get-Date
$p = Start-Process -FilePath 'C:\Satyam\dev\flutter\bin\flutter.bat' -ArgumentList 'build apk --release --no-pub --target-platform android-arm64 --android-skip-build-dependency-validation' -WorkingDirectory $repo -RedirectStandardOutput "$sp\build.out" -RedirectStandardError "$sp\build.err" -WindowStyle Hidden -PassThru
$null = $p.Handle
$low = 99; $strikes = 0; $stopped = $false
while (-not $p.HasExited) {
  Start-Sleep -Seconds 5
    $free = (Get-Counter '\Memory\Available MBytes').CounterSamples[0].CookedValue / 1024
  $low = [Math]::Min($low, $free)
  if ($free -lt 0.35) { $strikes++ } else { $strikes = 0 }
  if ($strikes -ge 3) {
    $stopped = $true
    taskkill /T /F /PID $p.Id | Out-Null
    # Only Java started by this build, from the build's own JDK.
    Get-Process java -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\Satyam\Android\jdk-17\*' -and $_.StartTime -ge $start } | Stop-Process -Force -Confirm:$false
    break
  }
}
Get-Process java -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\Satyam\Android\jdk-17\*' -and $_.StartTime -ge $start } | Stop-Process -Force -Confirm:$false
"lowest free memory {0:N2} GB; stopped for memory: {1}; minutes {2:N1}; exit {3}" -f $low, $stopped, ((Get-Date) - $start).TotalMinutes, $p.ExitCode
Get-Content "$sp\build.out" -Tail 25
Get-Content "$sp\build.err" -Tail 15
$a = Get-Item $apk
"{0} {1:N1} MB {2}" -f $a.FullName, ($a.Length / 1MB), $a.LastWriteTime
if ($stopped -or $p.ExitCode -ne 0 -or $a.LastWriteTime -lt $start) { 'RESULT: FAILED'; exit 1 }
'RESULT: OK'
