# Animation Brain

**Tell Claude once. It remembers in every video after that.**

Claude forgets your corrections when you start a new session. This skill keeps them. It also learns the *idea* behind each one, so it helps in videos that look nothing like the last one.

> **You say:** "the car's tires are scratching"
>
> **It learns:** what touches the ground holds still where it touches
>
> **Next video, a grandma on a bicycle in the snow:** it checks that the bicycle wheels roll exactly as far as she travels, and that her boots stay in their footprints. It doesn't look for car tires, and it leaves the floating ducks alone.

It works for any kind of animation Claude makes for you: 3D, 2D, blocky, paper, motion graphics. You can start from an empty folder.

## Install

Open Claude Code and paste this:

```
Install the skill from https://github.com/aceadones/animation-brain for me: copy its skills/animation-brain folder to .claude/skills/animation-brain in my user folder. Then use it to set up my animation brain here.
```

That's all. It makes a small `Brain` folder and tells every new Claude Code session to read it.

<details>
<summary>Install it as a plugin instead</summary>

In a Claude Code terminal session (version 2.1.337 or newer):

```
/plugin install aceadones/animation-brain
```

Then type `set up animation brain`.

</details>

## Use it

Make videos the way you do now, and talk normally.

| Say | What happens |
|---|---|
| "she stops and her hair just freezes, weird" | It fixes this video and keeps the idea for all the others |
| "new video, a fox who's scared of the dark" | It plans the shots, then works out what could go wrong in *these* shots |
| "you pick the story" | It reads every story you've told and makes one that's new |
| "perfect, exactly like this" | It learns what to keep doing |
| "continue the fox one" | A new session picks up where the last one stopped |
| "what have you learned?" | It tells you, in a few lines |
| "tidy my animation folder" | It sorts old videos, notes and sounds into place. Nothing is deleted, it asks first, and it can undo everything |

## Where it's kept

In plain notes on your own computer. If you use [Obsidian](https://obsidian.md) (free, optional), choose *Open folder as vault* and pick the `Brain` folder.

```
Your folder/
  Brain/
    Home.md        read at the start of every session, one line per lesson
    Lessons/       one note per idea, with your exact words
    Videos/        one note per video: shots, checks, where it stands
    Style.md       the look that stays the same
    Stories.md     every story told, so the next one is new
    Toolbox.md     commands and settings that work on your computer
  Projects/        the working files of each video
```

You can read and change every note yourself. Delete a line and it's gone from memory.

## How it decides what to check

1. You say something is wrong. It finds out *why* it looked wrong.
2. It takes the objects out of it. "Car tires" becomes "the part that touches".
3. It tests the idea on scenes that have nothing in common with yours, and notes when to leave it alone, such as a car that drifts on purpose.
4. In a new video, it goes through the shots and asks where that idea happens *here*. If it doesn't, it's skipped.

## Good to know

- It needs Claude Code on your computer (Windows, Mac or Linux). [ffmpeg](https://ffmpeg.org) helps it look at finished videos.
- It checks frames and measurements. It can't hear sound or feel timing the way you do, so watch the video before you post it.
- The folder tidying was tested on Linux with Windows' script language, PowerShell, but not yet on a real Windows computer.

## Where the ideas come from

Written from scratch, after reading how others solve parts of this:

- Learning from corrections: [self-improving-agent](https://github.com/pskoett/self-improving-agent)
- Small edits, so a memory doesn't wear away: [Agentic Context Engineering](https://arxiv.org/abs/2510.04618)
- Knowing when feedback should *not* apply: [Learning from Verbal Feedback without Overgeneralization](https://arxiv.org/abs/2402.10893)
- Obsidian as Claude's memory: [claude-obsidian](https://github.com/AgriciDaniel/claude-obsidian) and [obsidian-skills](https://github.com/kepano/obsidian-skills)
- Reviewing motion from frames: [shot-sheet-qc](https://github.com/wshobson/agents), [blender-agent-studio](https://github.com/ifbars/blender-agent-studio) and [scenario-labs skills](https://github.com/scenario-labs/skills)

Made by NextLayer Labs. [MIT licence](LICENSE).
