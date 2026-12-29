---
name: animation-brain
description: Makes Claude learn from feedback on animated videos and never need telling twice. Every remark is kept as an idea in an Obsidian vault and applied to completely different videos, in every new session. Use for ANY animation or animated-video work, in any style or tool (Blender, Python, three.js, Remotion, 2D, 3D, stop motion, motion graphics) - starting a video or story, building or rendering shots, checking or fixing a render - and whenever the person says something looks wrong, right, or "do it like this" ("the tires are scratching", "she floats", "too fast", "perfect, keep this"). Also for "remember this", "I already told you", "what have you learned", continuing an earlier video, "set up animation brain", and tidying an animation folder.
---

# Animation Brain

The person should have to say a thing once. You forget between sessions; the vault doesn't. So what they tell you goes into the vault as an idea that can travel, and every new video is read against those ideas before anyone has to say it again.

**The three jobs**

1. **Learn.** Turn "the car's tires are scratching" into the idea behind it: *what touches the ground holds still where it touches*.
2. **Carry over.** In a new video, ask where that idea lives *in these shots*: a bicycle's wheels, feet on a pavement, a cup pushed across a table. Don't go looking for car tires.
3. **Keep it fresh.** The style stays. The story is new every time.

## Find the brain first

The brain is a folder called `Brain` with `Home.md` in it. `Home.md` is normally loaded for you at the start of the session. If you can't see it:

1. Read `~/.claude/rules/animation-brain.md`, which holds its path.
2. No such file, or nothing at that path: look for `Brain/Home.md` in the current folder and the folders above it.
3. Still nothing: this is a first run. Follow [references/first-run.md](references/first-run.md). It takes a minute, then you go on with what they asked.

Read `Home.md` before any animation work. It is short on purpose. Open a lesson, `Style.md` or `Stories.md` only when a step below calls for it.

## Starting a new video

1. **Story.** Read [references/stories.md](references/stories.md) and `Stories.md`. If they gave you a story, use it and fill the gaps. If not, it must be a new one. The look comes from `Style.md`.
2. **Video note.** Make `Brain/Videos/<date> <name>.md` from [templates/video.md](templates/video.md). Working files go in `Projects/<date> <name>/`.
3. **Shot list, then checks.** Read [references/checking.md](references/checking.md) and write this video's own checks *before* building. Building with the checks in mind is how a mistake gets avoided instead of found.
4. **Build**, then look at real frames against those checks before showing it to anyone.
5. **Show it** with one line on what you checked and one on what you couldn't judge, such as sound.

If they only want a plan, stop after step 3 and show them the shots and the checks.

**A new kind of animation**, such as paper cut-outs after years of 3D: the ideas still hold, the numbers may not. Take each lesson for *why* it exists and work out how that looks in this technique. A paper puppet's foot shouldn't slide either, but it may hop on every second frame on purpose. If the look differs, give it its own part in `Style.md`, so the two don't mix.

## When they tell you something about a video

This is the most important part. Whatever else is going on, do it **in the same turn**, because the session may end without warning.

1. **Fix it.** Keep the cut they saw: rename the video and copy its script, such as `name cut 1.mp4` and `render cut 1.py`, before you render the next one. They may like the old one better.
2. **Look at the fix** in real frames, as [references/checking.md](references/checking.md) says in parts 5 and 6. If this video has no checks yet, write them now.
3. **Learn it.** Read [references/learning.md](references/learning.md) and put it in the brain. One message can hold several lessons, so take them one at a time.
4. **Say it back** in one short line, in plain words, so they can correct you: *"Noted for every video: anything touching the ground holds still where it touches."*

Change what they pointed at and what it takes to make that right. Name anything you added on the way. If you see another fault they didn't mention, fix it when it's small and clearly a mistake; otherwise mention it in one line and leave it as **open** in the checks.

They won't say "remember this". A complaint, a "no, like this", a sigh, or a "yes, exactly like that" all count. Don't make a lesson out of silence, or out of your own guess about what they'd like.

If they say "I already told you", the brain failed, not them. Find the lesson, work out why this video's checks missed it, and repair *how to spot it*. If there is no lesson, write it now.

## Continuing in a new session

`Home.md` names the videos in progress under **Now**, newest first. Open the note of the one they mean and read **Where it stands**, then carry on from there. Never ask them to explain again what the note already says.

Before a session ends, and after each big step, bring **Where it stands** up to date: what's done, what's next, the exact command that renders it, and anything they're waiting to see.

## What goes where

| They said something about | It goes in |
|---|---|
| How things should move, touch, weigh, read or sound, in any video | a note in `Lessons/`, plus its line in `Home.md` |
| The look that every video shares: characters, colours, captions, camera, voice | `Style.md` |
| Only this video ("make her jacket red here") | the video's note, under **What was said** |
| The story: too similar, too sad, a better ending | `Stories.md` |
| Tools: a command that works, a setting that's too slow | `Toolbox.md` |
| How they like you to work or talk | `Home.md`, under **Working together** |

When you can't tell whether a remark is for this video or for all of them, ask yourself if it would still be true with other characters in another place. If yes, it's a lesson.

## Rules for the brain

- **Add and edit, never rewrite.** Change the one line or note that needs it. Rewriting `Home.md` or a lesson in full is how memories get lost.
- **Their words stay word for word** in the lesson, with the date and the video. Your reading of them goes next to it, marked as yours.
- **Newer words win.** When they change their mind, update the rule and keep the old one as a dated line, so nobody flips it back.
- **One idea, one note.** Search `Lessons/` before making a new one. Two notes with the same cause become one.
- **Keep `Home.md` under about 80 lines.** One line per lesson, details in the note.
- **Nothing gets deleted.** A lesson that stopped being true gets `status: resting` and leaves `Home.md`.
- **No passwords, keys or private details** in any note, even if they appear in a message or a file.
- Links are Obsidian links, `[[Note name]]`. File names must work on Windows, so none of `\ / : * ? " < > |`.

## If they ask

- **"What have you learned?"** Tell them from `Home.md` in a few plain lines, newest first.
- **"Forget that."** Rest the lesson as above and say so.
- **"Tidy my folder."** Follow [references/tidy-folder.md](references/tidy-folder.md).
- **"Tidy the brain."** Run `check` on the `Brain` folder (the helper script is explained in [references/tidy-folder.md](references/tidy-folder.md)), then merge notes that share a cause and fix broken links.
