# Tidying a folder that already has videos in it

Optional. Do it when the person asks, or says yes to your offer. The brain works without it. The aim is a folder where everything has a place and nothing that was there before is lost.

**Never delete, never overwrite, never open up a working project and rearrange its insides.**

The layout to aim for is in [first-run.md](first-run.md).

## The helper script

It moves things without being able to overwrite anything, and it can undo. On Windows use `scripts/brain.ps1`, elsewhere `scripts/brain.py`. Both take the same commands.

```
powershell -NoProfile -ExecutionPolicy Bypass -File "<this skill>\scripts\brain.ps1" scan "<folder>"
python3 "<this skill>/scripts/brain.py" scan "<folder>"
```

| Command | What it does |
|---|---|
| `scan <folder>` | lists what's there; changes nothing |
| `said <output file>` | gathers what they typed in earlier Claude Code sessions on this computer; changes nothing else |
| `plan <folder> <plan.csv>` | tests a moving plan; changes nothing |
| `move <folder> <plan.csv>` | does it, and writes a log of every move |
| `undo <log.csv>` | puts everything back |
| `check <Brain folder>` | finds broken links and lessons missing from Home |

If the script can't run, do the same by hand: one item at a time, never onto something that exists, with a written list of every move.

## Steps

### 1. Find the folder

Use the one you're in, if it holds their animation work. Otherwise ask which one. It has to be one folder of theirs, not a whole drive, the user folder, Desktop, Documents or Downloads. If their videos are spread over several places, make a new `Animation` folder and leave the rest where it is until they say.

### 2. Look

Run `scan`. Read the notes, `CLAUDE.md` files and readmes it lists. For each project, find out what it is from its files, not its name.

### 3. Rescue what they already said

They have corrected Claude before, and those words may still be on this computer. Do this **before moving anything**, because Claude's own notes are filed by folder path. Old sessions are also cleaned up after a while.

- Claude's own notes: `~/.claude/projects/*/memory/*.md`
- Earlier sessions: run `said` with an output file in the temporary folder, then read it. Pick out remarks about how videos look, move, sound and are told. Ignore the rest. Never copy passwords or keys.

`said` also shows the folder each session ran in. If their videos were made somewhere else too, tell them at the end.

### 4. Fill the brain

If there is no brain yet, do [first-run.md](first-run.md) first. Then add what you found. Don't make them fill in a form.

- **Lessons:** each old correction, through [learning.md](learning.md), marked with where it came from. If you don't know the date, use the file's own date. If you don't know the video, use `videos: []`.
- **Unclear old remarks**, such as "hair is wrong here" under a picture you don't have: keep the words, say they're unclear, and don't count them in `times`.
- **Style:** what the finished videos share. Mark guesses with "(seen, not said)".
- **Stories:** each story already told.

Notes about single videos come later, in step 8, when their folders have their final place.

### 5. Plan the moves

Write `plan.csv` in the temporary folder, with paths inside their folder:

```
from,to,why
robot dance FINAL2,Projects/Robot dance,a finished video
char_base.py,Library/Scripts/char_base.py,used by three videos
notes.txt,Brain/Notes/notes.md,old notes
```

- **A project moves whole**, as one line. Its inside stays as it is, mess included, because its code expects that. Two versions of one video go side by side: `Projects/Robot dance/first` and `Projects/Robot dance/FINAL2`.
- **Old text notes** go to `Brain/Notes` with the ending `.md`, because Obsidian doesn't list `.txt` files. The text itself stays untouched.
- **Reaches outside with `..`:** move it together with what it points to, so that both keep the same distance. Otherwise leave both.
- **Mentions a full path:** what it points *to* stays where it is. If nothing in this folder is meant, the script can move.
- **A folder with its own `.git`** moves whole or not at all. When in doubt, leave it.
- **Leave alone:** `.claude`, `CLAUDE.md`, `node_modules`, and anything that's running or rendering.
- Copies and "final2" versions all move. You don't decide which one is the good one.
- Not sure what it is? `Unsorted/`.

Run `plan`. Fix what it reports.

### 6. One yes

Show them, in a few lines: what goes where, what stays, what you couldn't place, and that it can all be undone. Ask once.

If they say no to the moving, leave their files where they are and do the rest.

### 7. Move and test

Run `move`. It compares the number of files and their total size before and after. Then check that each project still starts, with its cheapest command, such as one low-quality frame. If a path broke, copy that file to `Brain/Notes/before-the-move/` first, then fix the path. If it can't be fixed simply, move that project back.

### 8. Notes on the videos, and the last check

- Write a note in `Videos/` for each video, from [../templates/video.md](../templates/video.md), with the project's new path and where it stands. No known date means no date in the name.
- A picture or video that won't open gets a line in its note, and you tell them. Don't guess what's in it.
- If something is still in progress, name it under **Now** in `Home.md`.
- Run `check` and fix what it finds.

### 9. Tell them

In a few lines: what moved, which old remarks you rescued, anything you left alone and why, anything that won't open, and that it can be undone.
