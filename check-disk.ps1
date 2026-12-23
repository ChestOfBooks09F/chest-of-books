$paths = @(
  'C:\Users\Student\AppData\Local\Temp',
  'C:\Users\Student\.gradle',
  'C:\Users\Student\.android',
  'C:\Users\Student\AppData\Local\Android',
  'C:\Users\Student\AppData\Local\Google',
  'C:\Users\Student\AppData\Local\npm-cache',
  'C:\Users\Student\AppData\Local\Pub\Cache',
  'C:\Users\Student\Downloads',
  'C:\Users\Student\Documents',
  'C:\Users\Student\Videos',
  'C:\Users\Student\Pictures',
  'C:\Users\Student\Desktop',
  'C:\Windows\SoftwareDistribution\Download',
  'C:\Windows\Temp',
  'C:\Program Files\Microsoft'
)
foreach ($p in $paths) {
  if (Test-Path $p) {
    $s = (Get-ChildItem $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    '{0,8:N1} GB  {1}' -f ($s/1GB), $p
  }
}
