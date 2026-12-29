# First run

The brain takes a minute to make, and it starts working with the first remark. Don't interview the person and don't make them wait: set it up, say one line about it, and get on with the video they came for.

## 1. Choose the folder

Use the folder you're in, if it's one they work in. If it belongs to a single video, use the folder above it, because the brain is for all of them. If you're in no particular folder, make `Animation` in their user folder. The brain belongs inside one ordinary folder, not in a drive's top level, Desktop, Documents or Downloads.

## 2. Make it

```
Animation/                 their folder, whatever it's called
  Brain/                   the Obsidian vault: only notes and small pictures
    Home.md                read at the start of every session
    Style.md
    Stories.md
    Toolbox.md
    Lessons.base           a table of the lessons, inside Obsidian
    Lessons/               one note per idea
    Videos/                one note per video
    Notes/                 older notes they already had
    Pictures/              small stills used in notes
  Projects/                one folder per video: code, audio, frames, renders
  Library/                 used by more than one video
    Characters/  Scripts/  Sounds/  References/
  Unsorted/                whatever you couldn't place
```

The vault is `Brain`, not the whole folder, on purpose. Obsidian watches every file in a vault, and one video can have thousands of frames. Notes alone open at once, even on a small laptop.

Copy `Home.md`, `Style.md`, `Stories.md`, `Toolbox.md` and `Lessons.base` from this skill's `templates` into `Brain`, never over a file that exists. Make `Lessons`, `Videos`, `Notes` and `Pictures` in it. `lesson.md`, `video.md` and `rule.md` are patterns to write from, so they stay here. `Projects` and `Library` appear when something goes in them.

## 3. Make every session know about it

This is what stops the forgetting. Write `~/.claude/rules/animation-brain.md` from [../templates/rule.md](../templates/rule.md), with the real path of `Home.md`. On Windows that is `C:\Users\<name>\.claude\rules\`. It is a new file of its own, so their other settings aren't touched. Claude Code reads it at the start of every session, in any folder.

In the `@` line use forward slashes, even on Windows, and put a backslash before each space:

`@C:/Users/Sam/My\ Videos/Brain/Home.md`

If they don't want that file, the brain still works in any session where they mention it or use this skill.

## 4. Carry on

- **An empty or new folder:** say in one line that you'll remember from now on, and start on what they asked for. An empty brain is fine. The questions in [checking.md](checking.md) work from the first video.
- **They told you things already in this session:** put those in now, through [learning.md](learning.md).
- **There is older work here:** say in one line that you can also sort the folder and rescue old remarks from earlier sessions. Do it if they asked for it or say yes: [tidy-folder.md](tidy-folder.md).
- **Obsidian** is free and optional: *Open folder as vault*, then choose `Brain`. Everything works without it.
