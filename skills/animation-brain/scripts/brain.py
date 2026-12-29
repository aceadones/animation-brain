#!/usr/bin/env python3
"""Helper for the animation-brain skill. Python 3.8+, no packages needed.

It never deletes a file and never writes over one that exists.
brain.ps1 is the same tool for Windows computers without Python.
"""
import csv, datetime, json, os, re, sys

CODE = {".py", ".js", ".mjs", ".cjs", ".ts", ".tsx", ".jsx", ".json", ".html", ".css", ".sh", ".bat",
        ".cmd", ".ps1", ".toml", ".yaml", ".yml", ".txt", ".md"}
KEEP = {".git", ".claude", "claude.md", "claude.local.md", "node_modules"}
BAD_NAME = re.compile(r'[<>:"|?*\x00-\x1f]|[ .]$')
OUTSIDE = re.compile(r"""(?<![\w.])\.\.[\\/]""")
FULL_PATH = re.compile(r"""(?<![\w/\\.])(?:[A-Za-z]:[\\/]{1,2}(?=[\w ])|/(?:Users|home|mnt|Volumes)/)""")
LONGEST = 245  # Windows programs often stop at 260 characters


def stop(msg):
    print("STOP: " + msg)
    sys.exit(1)


def files_in(path):
    if os.path.isfile(path) or os.path.islink(path):
        yield path
        return
    for base, dirs, names in os.walk(path):
        for d in list(dirs):
            if os.path.islink(os.path.join(base, d)):
                dirs.remove(d)
                yield os.path.join(base, d)
        for n in names:
            yield os.path.join(base, n)


def totals(path):
    count = size = 0
    for f in files_in(path):
        count += 1
        try:
            size += os.lstat(f).st_size
        except OSError:
            pass
    return count, size


def root_of(arg):
    root = os.path.realpath(arg)
    if not os.path.isdir(root):
        stop("not a folder: " + arg)
    home = os.path.realpath(os.path.expanduser("~"))
    wide = {home, os.path.dirname(home)} | {os.path.join(home, d) for d in ("Desktop", "Documents", "Downloads")}
    wide |= {os.path.join(home, "OneDrive")} | {os.path.join(home, "OneDrive", d) for d in ("Desktop", "Documents")}
    if root in wide or os.path.dirname(root) == root:
        stop("that is a whole drive or a personal main folder. Choose one folder inside it.")
    return root


def scan(folder):
    root = root_of(folder)
    n, size = totals(root)
    print("%s\n%d files, %.1f MB\n" % (root, n, size / 1e6))
    print("%-7s %9s  %-10s  %s" % ("files", "MB", "newest", "name (main kinds)"))
    for name in sorted(os.listdir(root), key=str.lower):
        path = os.path.join(root, name)
        kinds, newest, count, big = {}, 0, 0, 0
        for f in files_in(path):
            count += 1
            try:
                st = os.lstat(f)
            except OSError:
                continue
            big += st.st_size
            newest = max(newest, st.st_mtime)
            ext = os.path.splitext(f)[1].lower() or "none"
            kinds[ext] = kinds.get(ext, 0) + 1
        top = ", ".join("%s %d" % (k, kinds[k]) for k in sorted(kinds, key=lambda k: (-kinds[k], k))[:4])
        day = datetime.date.fromtimestamp(newest).isoformat() if newest else "-"
        print("%-7d %9.1f  %-10s  %s%s (%s)" % (count, big / 1e6, day, name, "/" if os.path.isdir(path) else "", top))
    notes, outside, full, special = [], [], [], []
    for base, dirs, names in os.walk(root):
        for d in list(dirs):
            if d.lower() in KEEP or d == ".obsidian":
                special.append(os.path.relpath(os.path.join(base, d), root))
                dirs.remove(d)
        for nme in names:
            path = os.path.join(base, nme)
            ext = os.path.splitext(nme)[1].lower()
            rel = os.path.relpath(path, root).replace(os.sep, "/")
            if ext == ".md" or nme.lower() in ("notes.txt", "readme.txt"):
                notes.append(rel)
            if ext not in CODE or os.path.getsize(path) > 1000000:
                continue
            with open(path, encoding="utf-8", errors="replace") as f:
                for i, line in enumerate(f, 1):
                    if OUTSIDE.search(line):
                        outside.append("%s:%d  %s" % (rel, i, line.strip()[:110]))
                    if FULL_PATH.search(line):
                        full.append("%s:%d  %s" % (rel, i, line.strip()[:110]))
    for title, rows in (("Notes to read", notes), ("Leave as they are", special),
                        ("Reaches outside its own folder (a move can break it)", outside),
                        ("Mentions a full path (a move can break it)", full)):
        print("\n%s: %d" % (title, len(rows)))
        for r in rows[:60]:
            print("  " + r)
        if len(rows) > 60:
            print("  ... and %d more" % (len(rows) - 60))


def read_plan(root, plan):
    with open(plan, encoding="utf-8-sig", newline="") as f:
        rows = [r for r in csv.DictReader(f) if (r.get("from") or "").strip()]
    if not rows:
        stop("the plan is empty, or its first line isn't from,to,why")
    problems, out, seen = [], [], {}

    def inside(rel):
        rel = rel.strip().replace("\\", "/").strip("/")
        path = os.path.normpath(os.path.join(root, *rel.split("/")))
        return path, rel, path != root and path.startswith(root + os.sep) and ".." not in rel.split("/")

    for i, r in enumerate(rows, 2):
        src, srel, ok1 = inside(r["from"])
        dst, drel, ok2 = inside(r.get("to") or "")
        where = "line %d (%s): " % (i, srel)
        if not ok1 or not ok2:
            problems.append(where + "a path is empty or leaves the folder")
            continue
        parts = [p.lower() for p in srel.split("/")]
        if any(p in KEEP for p in parts):
            problems.append(where + "this one stays where it is")
        if not os.path.lexists(src):
            problems.append(where + "not there")
        if os.path.lexists(dst):
            problems.append(where + "something is already at " + drel)
        if (dst + os.sep).lower().startswith((src + os.sep).lower()):
            problems.append(where + "can't move into itself")
        for p in drel.split("/"):
            if BAD_NAME.search(p):
                problems.append(where + "Windows can't use the name " + p)
        for kind, path in (("from", src), ("to", dst)):
            for k, other, line in seen.get("all", []):
                if line == i:
                    continue
                a, b = path.lower() + os.sep, other.lower() + os.sep
                if k == kind and (a == b or (kind == "from" and (a.startswith(b) or b.startswith(a)))):
                    problems.append(where + "clashes with line %d" % line)
                if k != kind and (a.startswith(b) if kind == "to" else b.startswith(a)):
                    problems.append(where + "one of these two goes into something the other moves away: line %d" % line)
            seen.setdefault("all", []).append((kind, path, i))
        if os.path.lexists(src):
            longest = max([len(f) - len(src) for f in files_in(src)] or [0]) + len(dst)
            if os.name == "nt" and longest > LONGEST:
                problems.append(where + "path gets too long for Windows (%d)" % longest)
        out.append((src, dst))
    return out, problems


def plan(folder, file, quiet=False):
    root = root_of(folder)
    rows, problems = read_plan(root, file)
    for p in problems:
        print("PROBLEM " + p)
    if problems:
        stop("%d problem(s). Nothing was moved." % len(problems))
    if not quiet:
        for a, b in rows:
            print("%s -> %s" % (os.path.relpath(a, root), os.path.relpath(b, root)))
        print("\nPlan is fine: %d moves. Nothing was moved yet." % len(rows))
    return root, rows


def safe_move(a, b):
    os.makedirs(os.path.dirname(b), exist_ok=True)
    if os.path.lexists(b):
        raise FileExistsError(b)
    os.rename(a, b)


def move(folder, file):
    root, rows = plan(folder, file, quiet=True)
    before = totals(root)
    logs = os.path.join(root, "Brain", "Notes")
    os.makedirs(logs, exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y-%m-%d %H%M%S")
    log = os.path.join(logs, "moves %s.csv" % stamp)
    done = 0
    with open(log, "x", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["root", "from", "to"])
        for a, b in rows:
            try:
                safe_move(a, b)
            except OSError as e:
                f.flush()
                print("Undo log: " + log)
                stop("couldn't move %s (%s). %d of %d are done; the rest wasn't touched." % (a, e, done, len(rows)))
            w.writerow([root, os.path.relpath(a, root), os.path.relpath(b, root)])
            f.flush()
            done += 1
    count, size = totals(root)
    count, size = count - 1, size - os.path.getsize(log)
    print("Moved %d. Files before %d, after %d. Bytes before %d, after %d." % (done, before[0], count, before[1], size))
    print("Undo log: " + log)
    if (count, size) != before:
        stop("the totals differ. Something else may be writing in this folder; look before going on.")


def undo(log):
    with open(log, encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    left = 0
    for r in reversed(rows):
        a, b = os.path.join(r["root"], r["from"]), os.path.join(r["root"], r["to"])
        if not os.path.lexists(b) or os.path.lexists(a):
            print("LEFT %s (it moved again, or its old place is taken)" % r["to"])
            left += 1
            continue
        safe_move(b, a)
        print("back: " + r["from"])
    print("%d put back, %d left. New empty folders were kept." % (len(rows) - left, left))


def said(out):
    base = os.path.join(os.path.expanduser("~"), ".claude", "projects")
    if os.path.lexists(out):
        stop("already exists: " + out)
    found = []
    for path in files_in(base) if os.path.isdir(base) else []:
        if not path.endswith(".jsonl") or "subagents" in path.replace("\\", "/").split("/"):
            continue
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                if '"user"' not in line:
                    continue
                try:
                    j = json.loads(line)
                except ValueError:
                    continue
                if not isinstance(j, dict) or j.get("type") != "user" or j.get("isMeta"):
                    continue
                c = (j.get("message") or {}).get("content")
                texts = [c] if isinstance(c, str) else [b.get("text", "") for b in c or []
                                                       if isinstance(b, dict) and b.get("type") == "text"]
                pic = "[with a picture] " if isinstance(c, list) and any(
                    isinstance(b, dict) and b.get("type") == "image" for b in c) else ""
                for t in texts:
                    t = t.strip()
                    if t and not t.startswith("<") and not t.startswith("Caveat:"):
                        found.append((j.get("timestamp") or "", j.get("cwd") or "", pic + t[:1500]))
    found.sort()
    with open(out, "x", encoding="utf-8") as f:
        last = None
        for when, cwd, t in found:
            if cwd != last:
                f.write("\n## %s\n\n" % cwd)
                last = cwd
            f.write("- %s: %s\n" % (when[:10], t.replace("\n", "\n  ")))
    print("%d messages written to %s" % (len(found), out))


def check(brain):
    if not os.path.isfile(os.path.join(brain, "Home.md")) and os.path.isfile(os.path.join(brain, "Brain", "Home.md")):
        brain = os.path.join(brain, "Brain")
    if not os.path.isfile(os.path.join(brain, "Home.md")):
        stop("no Home.md in " + brain)
    notes = {}
    for path in files_in(brain):
        rel = os.path.relpath(path, brain).replace(os.sep, "/")
        if path.endswith(".md") and not rel.startswith("."):
            with open(path, encoding="utf-8", errors="replace") as f:
                notes[rel] = f.read()
    names = {os.path.splitext(os.path.basename(r))[0].lower() for r in notes}
    names |= {os.path.splitext(r)[0].lower() for r in notes}
    names |= {os.path.basename(p).lower() for p in files_in(brain)}
    wrong = []
    for rel, text in sorted(notes.items()):
        text = re.sub(r"<!--.*?-->|```.*?```|`[^`\n]*`", "", text, flags=re.S)
        for link in re.findall(r"\[\[([^\]|#^]+)", text):
            if link.strip().rstrip("\\").lower() not in names:
                wrong.append("%s: no note called [[%s]]" % (rel, link.strip()))
    home = notes["Home.md"].lower()
    lessons = [r for r in notes if r.startswith("Lessons/")]
    for rel in sorted(lessons):
        name = os.path.splitext(os.path.basename(rel))[0]
        resting = re.search(r"^status:\s*resting", notes[rel], re.M)
        if ("[[" + name.lower()) not in home and not resting:
            wrong.append("%s: not on Home.md, so new sessions won't see it" % rel)
        if resting and ("[[" + name.lower()) in home:
            wrong.append("%s: resting, but still on Home.md" % rel)
        for field in ("when", "times", "last_seen", "status"):
            if not re.search(r"^%s:\s*\S" % field, notes[rel], re.M):
                wrong.append("%s: %s is missing" % (rel, field))
    lines = notes["Home.md"].count("\n") + 1
    if lines > 90:
        wrong.append("Home.md: %d lines; keep it under about 80" % lines)
    for w in wrong:
        print("FIX " + w)
    print("%d notes, %d lessons, Home.md %d lines, %d to fix" % (len(notes), len(lessons), lines, len(wrong)))


COMMANDS = {"scan": (scan, 1), "plan": (plan, 2), "move": (move, 2), "undo": (undo, 1), "said": (said, 1), "check": (check, 1)}

if __name__ == "__main__":
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except AttributeError:
            pass
    args = sys.argv[1:]
    if not args or args[0] not in COMMANDS or len(args) - 1 != COMMANDS[args[0]][1]:
        print("Use: brain.py scan <folder> | plan <folder> <plan.csv> | move <folder> <plan.csv> | undo <log.csv> | said <output file> | check <Brain folder>")
        sys.exit(2)
    COMMANDS[args[0]][0](*args[1:])
