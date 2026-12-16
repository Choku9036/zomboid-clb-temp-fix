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
if (-not (Test-Path $jar)) { "STOP: jar not found at $jar" } elseif (Test-Path "$jar.orig") { "STOP: backup $jar.orig already exists" } elseif (Test-Path "$jar.new") { "STOP: $jar.new already exists. Delete it and run again." } else {
  $ok = $true
  $src = [IO.Compression.ZipFile]::OpenRead($jar)
  foreach ($n in $names) {
    $t = $l1.GetString((Get-EntryBytes $src $n))
    if (([regex]::Matches($t, [regex]::Escape($old))).Count -ne 1) { "STOP: expected text not found exactly once in $n. Nothing was changed."; $ok = $false }
  }
  if (-not $ok) { $src.Dispose() } else {
    # Build a fresh copy of the jar with the two class files changed. The real jar is not touched until the end.
    $count = $src.Entries.Count
    $dst = [IO.Compression.ZipFile]::Open("$jar.new", 'Create')
    foreach ($e in $src.Entries) {
      $ne = $dst.CreateEntry($e.FullName, 'Optimal')
      $ne.LastWriteTime = $e.LastWriteTime
      if (-not $e.FullName.EndsWith('/')) {
        $out = $ne.Open()
        if ($names -contains $e.FullName) {
          $b = $l1.GetBytes($l1.GetString((Get-EntryBytes $src $e.FullName)).Replace($old, $new))
          $out.Write($b, 0, $b.Length)
        } else {
          $in = $e.Open(); $in.CopyTo($out); $in.Close()
        }
        $out.Close()
      }
    }
    $dst.Dispose()
    $src.Dispose()
    $chk = [IO.Compression.ZipFile]::OpenRead("$jar.new")
    if ($chk.Entries.Count -ne $count) {
      $chk.Dispose()
      "STOP: the new jar has the wrong number of files. Your jar was not changed. Delete $jar.new"
    } else {
      $lines = foreach ($n in $names) { "$n  " + [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash((Get-EntryBytes $chk $n))).Replace('-','') }
      $chk.Dispose()
      Copy-Item $jar "$jar.orig"
      Move-Item "$jar.new" $jar -Force
      "Backup saved as $jar.orig"
      "Patched. These two lines should match the README:"
      $lines
    }
  }
}
