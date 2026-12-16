# Patch-CLB-42.23.ps1
# Changes one character in two class files inside CapacityLimitBypass.jar so CLB's
# startup check accepts Project Zomboid 42.23.0. Makes a backup first.
# Not an official fix. Credit for CLB goes to dane.

# Change this path if your game is installed somewhere else.
$jar = 'C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar'

$old = 'Lzombie/network/IConnection;Ljava/lang/String;)V'
$new = 'Lzombie/network/IConnection;Ljava/lang/String;)Z'
$names = 'clb/impl/PatchValidator.class','clb/impl/CapacityTransformer$GameServerVisitor.class'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$l1 = [Text.Encoding]::GetEncoding(28591)
function Get-EntryBytes($zip, $n) { $s = $zip.GetEntry($n).Open(); $m = New-Object IO.MemoryStream; $s.CopyTo($m); $s.Close(); ,$m.ToArray() }
if (-not (Test-Path $jar)) { "STOP: jar not found at $jar" } elseif (Test-Path "$jar.orig") { "STOP: backup $jar.orig already exists" } else {
  $ok = $true
  $z = [IO.Compression.ZipFile]::OpenRead($jar)
  foreach ($n in $names) {
    $t = $l1.GetString((Get-EntryBytes $z $n))
    if (([regex]::Matches($t, [regex]::Escape($old))).Count -ne 1) { "STOP: expected text not found exactly once in $n. Nothing was changed."; $ok = $false }
  }
  $z.Dispose()
  if ($ok) {
    Copy-Item $jar "$jar.orig"
    $z = [IO.Compression.ZipFile]::Open($jar, 'Update')
    foreach ($n in $names) {
      $t = $l1.GetString((Get-EntryBytes $z $n)).Replace($old, $new)
      $b = $l1.GetBytes($t)
      $z.GetEntry($n).Delete()
      $w = $z.CreateEntry($n).Open(); $w.Write($b, 0, $b.Length); $w.Close()
    }
    $z.Dispose()
    "Backup saved as $jar.orig"
    "Patched. These two lines should match the README:"
    $z = [IO.Compression.ZipFile]::OpenRead($jar)
    foreach ($n in $names) { "$n  " + [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash((Get-EntryBytes $z $n))).Replace('-','') }
    $z.Dispose()
  }
}
