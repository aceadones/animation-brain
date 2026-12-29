# Turning a remark into a lesson

A remark is about one thing in one shot. The next video won't have that thing. So keep the remark, but learn the idea.

## The climb

Work through these in order. It takes a minute and it is the whole point of the skill.

1. **Their words.** Copy them exactly.
2. **What the eye saw.** Open the frames around that moment. What would a stranger point at?
3. **Why it looked wrong.** Find the cause, in the scene or the code if you can: *the car moved 4 m while its wheels turned enough for 1 m.* If you can't confirm it, write "probably".
4. **Swap things for the job they were doing.** Car becomes *something that travels*. Tires become *the part that touches*. Road becomes *what it touches*. Now say the rule with only those words: *the part that touches a surface stays put on that surface while it's touching.*
5. **Try it on strangers.** Name three scenes that have nothing in common with the first, where the rule catches a real mistake: *a child running, a bicycle turning a corner, a crate being pushed.* Then name two that look similar, where it must stay quiet: *a car drifting on purpose, a ghost gliding.*
   - Can't find three? You stopped too low. Climb one more step.
   - It fits every shot ever made ("make it realistic")? You climbed too high. Come back down.

Most remarks climb one or two steps. Some don't climb at all. "Her jacket should be red" is a fact about her, so it belongs in the video's note or in `Style.md`.

**If their words could mean two different faults** that need different fixes, look at the frames first, since that usually settles it. Ask only if it doesn't, in one short question.

## Is it already there?

Search `Lessons/` for the cause, not for the object. "The feet are skating" and "the tires are scratching" are one lesson.

- **Same cause:** open that note. Add the new case under **What was said**, add 1 to `times`, set `last_seen`, and sharpen **How to spot it** with whatever would have caught it this time. If `when` changes, change its line in `Home.md` too.
- **Same area, other cause:** new note, and link the two.
- **It contradicts an old one:** newer words win. Put the old rule under **Before** with its dates.

## Writing the note

Use [../templates/lesson.md](../templates/lesson.md). The name of the note *is* the rule, as a short plain sentence: `What touches the ground holds still.md`.

The parts that do the work in the next video:

- **`when`** describes the situation by what is happening, never by the object. Good: *something rests, steps, rolls or is pushed on a surface.* Bad: *cars, bikes and shoes.* A list of objects only finds the objects on the list.
- **How to spot it** is a question to ask of any shot, plus where to look in the frames.
- **Leave it alone when** keeps the lesson from spoiling a choice made on purpose.

Then add its line to `Home.md`:

`- [[What touches the ground holds still]] - when something rests, steps, rolls or is pushed on a surface`

At `times: 2` or more, move its line up to **Look here first** in `Home.md`.

## Praise is a lesson too

"This one is perfect" tells you what to keep. Work out what made it good, the same way, and write it as something to do again. Mark it `kind: keep`. Praise for the look ("the snow and the little trees are perfect") goes in `Style.md` instead, with the place in the code to start from. A plain "nice!" means leave the rest as it is; it isn't a lesson yet.

## Three examples, to show the size of the climb

| They said | Too low | Right | Too high |
|---|---|---|---|
| "The car's tires are scratching" | Car tires must not scratch | What touches a surface holds still where it touches | Motion must be realistic |
| "Her hair stops dead when she stops" | Hair keeps moving after she stops | Loose parts arrive late and settle after the body | Add secondary motion |
| "I couldn't read what the letter said" | Show the letter for longer | Anything the viewer must read stays still and big until it's been read twice | Make things clear |
