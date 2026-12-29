# Helper for the animation-brain skill, for Windows. Needs nothing installed (Windows PowerShell 5.1 or newer).
# It never deletes a file and never writes over one that exists. brain.py is the same tool in Python.
param([string]$Command, [string]$One, [string]$Two)
$ErrorActionPreference = 'Stop'
$Sep = [IO.Path]::DirectorySeparatorChar
$Utf8 = New-Object Text.UTF8Encoding($false)
try { [Console]::OutputEncoding = $Utf8 } catch { Write-Verbose 'no console' }
$Keep = '.git', '.claude', 'claude.md', 'claude.local.md', 'node_modules'
$Code = '.py', '.js', '.mjs', '.cjs', '.ts', '.tsx', '.jsx', '.json', '.html', '.css', '.sh', '.bat', '.cmd', '.ps1', '.toml', '.yaml', '.yml', '.txt', '.md'

# Straight to the console, so the message shows even when a caller is collecting output.
function Stop-Here([string]$Message) { [Console]::Out.WriteLine("STOP: $Message"); exit 1 }
function Test-Any([string]$Path) { return ([IO.File]::Exists($Path) -or [IO.Directory]::Exists($Path)) }
function Get-Full([string]$Path) { return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path) }

# All files under a path, without following links to other places.
function Get-Every([string]$Path) {
    if ([IO.File]::Exists($Path)) { return , @(New-Object IO.FileInfo($Path)) }
    $found = New-Object Collections.Generic.List[object]
    $todo = New-Object Collections.Generic.Stack[string]
    $todo.Push($Path)
    while ($todo.Count -gt 0) {
        $dir = New-Object IO.DirectoryInfo($todo.Pop())
        foreach ($f in $dir.GetFiles()) { $found.Add($f) }
        foreach ($d in $dir.GetDirectories()) {
            if (-not ($d.Attributes -band [IO.FileAttributes]::ReparsePoint)) { $todo.Push($d.FullName) }
        }
    }
    return , $found.ToArray()
}
function Get-Total([string]$Path) {
    $size = [long]0; $all = Get-Every $Path
    foreach ($f in $all) { $size += $f.Length }
    return New-Object PSObject -Property @{ Count = $all.Count; Size = $size }
}
function Get-Root([string]$Path) {
    $root = (Get-Full $Path).TrimEnd('\', '/')
    if (-not [IO.Directory]::Exists($root)) { Stop-Here "not a folder: $Path" }
    $me = [Environment]::GetFolderPath('UserProfile')
    $wide = @($me, [IO.Path]::GetDirectoryName($me))
    foreach ($n in 'Desktop', 'Documents', 'Downloads', 'OneDrive', "OneDrive${Sep}Desktop", "OneDrive${Sep}Documents") { $wide += "$me$Sep$n" }
    foreach ($n in 'Desktop', 'MyDocuments') { $wide += [Environment]::GetFolderPath($n) }
    if (($wide -contains $root) -or ($null -eq [IO.Path]::GetDirectoryName("$root$Sep".TrimEnd($Sep))) -or ($root -match '^[A-Za-z]:$') -or ($root -eq '')) {
        Stop-Here 'that is a whole drive or a personal main folder. Choose one folder inside it.'
    }
    return $root
}
function Get-Rel([string]$Root, [string]$Path) { return $Path.Substring($Root.Length + 1) }

function Invoke-Scan([string]$Folder) {
    $root = Get-Root $Folder
    $t = Get-Total $root
    Write-Output $root
    Write-Output ('{0} files, {1:N1} MB' -f $t.Count, ($t.Size / 1e6))
    Write-Output ''
    Write-Output ('{0,-7} {1,9}  {2,-10}  {3}' -f 'files', 'MB', 'newest', 'name (main kinds)')
    $here = New-Object IO.DirectoryInfo($root)
    foreach ($item in ($here.GetFileSystemInfos() | Sort-Object Name)) {
        $isDir = [IO.Directory]::Exists($item.FullName)
        $all = Get-Every $item.FullName
        $size = [long]0; $new = [datetime]::MinValue; $kinds = @{}
        foreach ($f in $all) {
            $size += $f.Length
            if ($f.LastWriteTime -gt $new) { $new = $f.LastWriteTime }
            $e = $f.Extension.ToLower(); if (-not $e) { $e = 'none' }
            $kinds[$e] = 1 + $kinds[$e]
        }
        $top = ($kinds.GetEnumerator() | Sort-Object @{ e = 'Value'; Descending = $true }, Name | Select-Object -First 4 | ForEach-Object { '{0} {1}' -f $_.Name, $_.Value }) -join ', '
        $day = '-'; if ($all.Count) { $day = $new.ToString('yyyy-MM-dd') }
        $slash = ''; if ($isDir) { $slash = '/' }
        Write-Output ('{0,-7} {1,9:N1}  {2,-10}  {3}{4} ({5})' -f $all.Count, ($size / 1e6), $day, $item.Name, $slash, $top)
    }
    $notes = @(); $special = @(); $outside = @(); $full = @()
    $todo = New-Object Collections.Generic.Stack[string]; $todo.Push($root)
    while ($todo.Count -gt 0) {
        $dir = New-Object IO.DirectoryInfo($todo.Pop())
        foreach ($d in $dir.GetDirectories()) {
            if (($Keep -contains $d.Name) -or ($d.Name -eq '.obsidian')) { $special += (Get-Rel $root $d.FullName) }
            elseif (-not ($d.Attributes -band [IO.FileAttributes]::ReparsePoint)) { $todo.Push($d.FullName) }
        }
        foreach ($f in $dir.GetFiles()) {
            $rel = (Get-Rel $root $f.FullName).Replace('\', '/')
            if (($f.Extension -eq '.md') -or ('notes.txt', 'readme.txt' -contains $f.Name)) { $notes += $rel }
            if (($Code -notcontains $f.Extension) -or ($f.Length -gt 1000000)) { continue }
            $n = 0
            foreach ($line in [IO.File]::ReadAllLines($f.FullName)) {
                $n++
                $short = $line.Trim(); if ($short.Length -gt 110) { $short = $short.Substring(0, 110) }
                if ($line -match '(?<![\w.])\.\.[\\/]') { $outside += ('{0}:{1}  {2}' -f $rel, $n, $short) }
                if ($line -match '(?<![\w/\\.])(?:[A-Za-z]:[\\/]{1,2}(?=[\w ])|/(?:Users|home|mnt|Volumes)/)') { $full += ('{0}:{1}  {2}' -f $rel, $n, $short) }
            }
        }
    }
    $parts = @(
        @('Notes to read', $notes), @('Leave as they are', $special),
        @('Reaches outside its own folder (a move can break it)', $outside),
        @('Mentions a full path (a move can break it)', $full))
    foreach ($p in $parts) {
        $rows = @($p[1])
        Write-Output ''
        Write-Output ('{0}: {1}' -f $p[0], $rows.Count)
        $rows | Select-Object -First 60 | ForEach-Object { Write-Output "  $_" }
        if ($rows.Count -gt 60) { Write-Output ('  ... and {0} more' -f ($rows.Count - 60)) }
    }
}

# Reads and tests the plan. Leaves the result in $script:Rows and the root in $script:Root.
function Read-Plan([string]$Folder, [string]$File) {
    $root = Get-Root $Folder
    $script:Root = $root
    $script:Rows = @()
    $problems = @()
    $lines = @(Import-Csv -LiteralPath (Get-Full $File) -Encoding UTF8 | Where-Object { $_.from -and $_.from.Trim() })
    if (-not $lines.Count) { Stop-Here "the plan is empty, or its first line isn't from,to,why" }
    $i = 1
    foreach ($r in $lines) {
        $i++
        $srel = $r.from.Trim().Replace('\', '/').Trim('/')
        $drel = ''; if ($r.to) { $drel = $r.to.Trim().Replace('\', '/').Trim('/') }
        $where = "line $i ($srel): "
        $sp = $srel.Split('/'); $dp = $drel.Split('/')
        if (-not $srel -or -not $drel -or ($sp -contains '..') -or ($dp -contains '..') -or ($sp -contains '.') -or ($dp -contains '.') -or ($srel -match '^[A-Za-z]:') -or ($drel -match '^[A-Za-z]:')) {
            $problems += $where + 'a path is empty or leaves the folder'; continue
        }
        $src = $root + $Sep + ($sp -join $Sep); $dst = $root + $Sep + ($dp -join $Sep)
        foreach ($p in $sp) { if ($Keep -contains $p) { $problems += $where + 'this one stays where it is'; break } }
        if (-not (Test-Any $src)) { $problems += $where + 'not there' }
        if (Test-Any $dst) { $problems += $where + "something is already at $drel" }
        if (("$dst$Sep").ToLower().StartsWith(("$src$Sep").ToLower())) { $problems += $where + "can't move into itself" }
        foreach ($p in $dp) { if ($p -match '[<>:"|?*\x00-\x1f]|[ .]$') { $problems += $where + "Windows can't use the name $p" } }
        foreach ($o in $script:Rows) {
            $a = ("$src$Sep").ToLower(); $b = ($o.From + $Sep).ToLower(); $c = ("$dst$Sep").ToLower(); $d = ($o.To + $Sep).ToLower()
            if ($a.StartsWith($b) -or $b.StartsWith($a) -or ($c -eq $d)) { $problems += $where + "clashes with line $($o.Line)" }
            if ($c.StartsWith($b) -or $d.StartsWith($a)) { $problems += $where + "one of these two goes into something the other moves away: line $($o.Line)" }
        }
        if (Test-Any $src) {
            $longest = 0
            foreach ($f in (Get-Every $src)) { $longest = [Math]::Max($longest, $f.FullName.Length - $src.Length) }
            if (($Sep -eq '\') -and ($longest + $dst.Length -gt 245)) { $problems += $where + "path gets too long for Windows ($($longest + $dst.Length))" }
        }
        $script:Rows += New-Object PSObject -Property @{ From = $src; To = $dst; Line = $i }
    }
    if ($problems.Count) {
        $problems | ForEach-Object { Write-Output "PROBLEM $_" }
        Stop-Here "$($problems.Count) problem(s). Nothing was moved."
    }
}
# File.Move and Directory.Move fail when the target exists, which is what we want.
function Move-Safe([string]$From, [string]$To) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($To))
    if (Test-Any $To) { throw "something is already at $To" }
    if ([IO.Directory]::Exists($From)) { [IO.Directory]::Move($From, $To) } else { [IO.File]::Move($From, $To) }
}
function ConvertTo-Cell([string]$Text) { return '"' + $Text.Replace('"', '""') + '"' }

function Invoke-Move([string]$Folder, [string]$File) {
    Read-Plan $Folder $File
    $root = $script:Root
    $before = Get-Total $root
    $dir = "$root${Sep}Brain${Sep}Notes"
    [void][IO.Directory]::CreateDirectory($dir)
    $log = $dir + $Sep + 'moves ' + (Get-Date).ToString('yyyy-MM-dd HHmmss') + '.csv'
    if (Test-Any $log) { Stop-Here "already exists: $log" }
    # With a byte order mark, so Excel and Windows PowerShell both read the names right.
    [IO.File]::WriteAllText($log, "root,from,to`r`n", (New-Object Text.UTF8Encoding($true)))
    $done = 0
    foreach ($r in $script:Rows) {
        try { Move-Safe $r.From $r.To } catch {
            Write-Output "Undo log: $log"
            Stop-Here "couldn't move $($r.From) ($($_.Exception.Message)). $done of $($script:Rows.Count) are done; the rest wasn't touched."
        }
        $line = (ConvertTo-Cell $root) + ',' + (ConvertTo-Cell (Get-Rel $root $r.From)) + ',' + (ConvertTo-Cell (Get-Rel $root $r.To))
        [IO.File]::AppendAllText($log, "$line`r`n", $Utf8)
        $done++
    }
    $after = Get-Total $root
    $count = $after.Count - 1; $size = $after.Size - (New-Object IO.FileInfo($log)).Length
    Write-Output "Moved $done. Files before $($before.Count), after $count. Bytes before $($before.Size), after $size."
    Write-Output "Undo log: $log"
    if (($count -ne $before.Count) -or ($size -ne $before.Size)) { Stop-Here 'the totals differ. Something else may be writing in this folder; look before going on.' }
}
function Invoke-Undo([string]$Log) {
    $rows = @(Import-Csv -LiteralPath (Get-Full $Log) -Encoding UTF8)
    $left = 0
    for ($i = $rows.Count - 1; $i -ge 0; $i--) {
        $a = $rows[$i].root + $Sep + $rows[$i].from; $b = $rows[$i].root + $Sep + $rows[$i].to
        if (-not (Test-Any $b) -or (Test-Any $a)) { Write-Output "LEFT $($rows[$i].to) (it moved again, or its old place is taken)"; $left++; continue }
        Move-Safe $b $a
        Write-Output "back: $($rows[$i].from)"
    }
    Write-Output "$($rows.Count - $left) put back, $left left. New empty folders were kept."
}

function Invoke-Said([string]$OutFile) {
    $target = Get-Full $OutFile
    if (Test-Any $target) { Stop-Here "already exists: $OutFile" }
    $base = [Environment]::GetFolderPath('UserProfile') + "${Sep}.claude${Sep}projects"
    $found = New-Object Collections.Generic.List[object]
    if ([IO.Directory]::Exists($base)) {
        foreach ($file in (Get-Every $base)) {
            if (($file.Extension -ne '.jsonl') -or ($file.FullName.Split($Sep) -contains 'subagents')) { continue }
            $share = New-Object IO.FileStream($file.FullName, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
            $reader = New-Object IO.StreamReader($share, $Utf8)
            while ($null -ne ($line = $reader.ReadLine())) {
                # Tool results are the bulk of these files and hold nothing the person typed.
                if (-not $line.Contains('"user"') -or $line.Contains('"tool_result"') -or ($line.Length -gt 20000000)) { continue }
                # Windows PowerShell can't read very long JSON, and pictures make it long.
                if ($line.Length -gt 100000) { $line = [regex]::Replace($line, '"data":"[A-Za-z0-9+/=]{500,}"', '"data":""') }
                try { $j = $line | ConvertFrom-Json } catch { continue }
                if (($j.type -ne 'user') -or $j.isMeta) { continue }
                $c = $j.message.content
                $pic = ''; $texts = @(); if ($c -is [string]) { $texts = @($c) } else { foreach ($b in $c) { if ($b.type -eq 'text') { $texts += $b.text } elseif ($b.type -eq 'image') { $pic = '[with a picture] ' } } }
                foreach ($t in $texts) {
                    $t = ([string]$t).Trim()
                    if (-not $t -or $t.StartsWith('<') -or $t.StartsWith('Caveat:')) { continue }
                    if ($t.Length -gt 1500) { $t = $t.Substring(0, 1500) }
                    $when = $j.timestamp; if ($when -is [datetime]) { $when = $when.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ') }
                    $found.Add((New-Object PSObject -Property @{ When = [string]$when; Cwd = [string]$j.cwd; Text = $pic + $t }))
                }
            }
            $reader.Close()
        }
    }
    $sb = New-Object Text.StringBuilder; $last = $null
    foreach ($m in ($found | Sort-Object When, Cwd)) {
        if ($m.Cwd -ne $last) { [void]$sb.Append("`n## $($m.Cwd)`n`n"); $last = $m.Cwd }
        $day = $m.When; if ($day.Length -gt 10) { $day = $day.Substring(0, 10) }
        [void]$sb.Append("- ${day}: " + $m.Text.Replace("`r", '').Replace("`n", "`n  ") + "`n")
    }
    [IO.File]::WriteAllText($target, $sb.ToString(), $Utf8)
    Write-Output "$($found.Count) messages written to $target"
}

function Invoke-Check([string]$Folder) {
    $brain = (Get-Full $Folder).TrimEnd('\', '/')
    if (-not [IO.File]::Exists("$brain${Sep}Home.md") -and [IO.File]::Exists("$brain${Sep}Brain${Sep}Home.md")) { $brain = "$brain${Sep}Brain" }
    if (-not [IO.File]::Exists("$brain${Sep}Home.md")) { Stop-Here "no Home.md in $Folder" }
    $notes = @{}; $names = @{}
    foreach ($f in (Get-Every $brain)) {
        $rel = (Get-Rel $brain $f.FullName).Replace('\', '/')
        $names[$f.Name.ToLower()] = 1
        if (($f.Extension -eq '.md') -and -not $rel.StartsWith('.')) {
            $notes[$rel] = [IO.File]::ReadAllText($f.FullName)
            $names[$f.BaseName.ToLower()] = 1; $names[$rel.Substring(0, $rel.Length - 3).ToLower()] = 1
        }
    }
    $wrong = @(); $lessons = 0
    foreach ($rel in ($notes.Keys | Sort-Object)) {
        $text = [regex]::Replace($notes[$rel], '<!--.*?-->|```.*?```|`[^`\n]*`', '', 'Singleline')
        foreach ($m in [regex]::Matches($text, '\[\[([^\]|#^]+)')) {
            $link = $m.Groups[1].Value.Trim()
            if (-not $names.ContainsKey($link.TrimEnd('\').ToLower())) { $wrong += "${rel}: no note called [[$link]]" }
        }
        if (-not $rel.StartsWith('Lessons/')) { continue }
        $lessons++
        $name = '[[' + [IO.Path]::GetFileNameWithoutExtension($rel).ToLower()
        $onHome = $notes['Home.md'].ToLower().Contains($name)
        $resting = $notes[$rel] -match '(?m)^status:\s*resting'
        if (-not $onHome -and -not $resting) { $wrong += "${rel}: not on Home.md, so new sessions won't see it" }
        if ($onHome -and $resting) { $wrong += "${rel}: resting, but still on Home.md" }
        foreach ($field in 'when', 'times', 'last_seen', 'status') {
            if ($notes[$rel] -notmatch "(?m)^${field}:[ \t]*\S") { $wrong += "${rel}: $field is missing" }
        }
    }
    $lines = $notes['Home.md'].Split("`n").Count
    if ($lines -gt 90) { $wrong += "Home.md: $lines lines; keep it under about 80" }
    $wrong | ForEach-Object { Write-Output "FIX $_" }
    Write-Output "$($notes.Count) notes, $lessons lessons, Home.md $lines lines, $($wrong.Count) to fix"
}

$need = @{ scan = 1; plan = 2; move = 2; undo = 1; said = 1; check = 1 }
$given = 0; if ($One) { $given++ }; if ($Two) { $given++ }
if (-not $Command -or -not $need.ContainsKey($Command) -or ($need[$Command] -ne $given)) {
    Write-Output 'Use: brain.ps1 scan <folder> | plan <folder> <plan.csv> | move <folder> <plan.csv> | undo <log.csv> | said <output file> | check <Brain folder>'
    exit 2
}
switch ($Command) {
    'scan' { Invoke-Scan $One }
    'plan' {
        Read-Plan $One $Two
        foreach ($r in $script:Rows) { Write-Output "$(Get-Rel $script:Root $r.From) -> $(Get-Rel $script:Root $r.To)" }
        Write-Output ''
        Write-Output "Plan is fine: $($script:Rows.Count) moves. Nothing was moved yet."
    }
    'move' { Invoke-Move $One $Two }
    'undo' { Invoke-Undo $One }
    'said' { Invoke-Said $One }
    'check' { Invoke-Check $One }
}
