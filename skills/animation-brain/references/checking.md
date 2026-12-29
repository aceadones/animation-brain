# Checks made for this video

A fixed checklist finds last month's mistakes. Read *this* video and let it tell you what to look at.

## 1. Read the shots

In the video's note, write one row per shot. Say what's on screen, then what is **going on** in it. These questions pull that out. Skip the ones that don't apply.

- What **touches** what, and does it hold, step, roll, slide, hit or grab?
- What has **weight**, and what is carrying it?
- What **turns or bends**, and around which point?
- What is **loose** and follows later? Name *every* loose thing: what's worn, what hangs off it, what's carried, what lies inside that. One scarf swinging nicely hides the coat that doesn't.
- What **passes** close to or through something else?
- What must the viewer **look at, read or feel**, and do they get the time?
- What has to **match** the shot before it: place, light, side of the screen, clothes, what's in the hand?
- What does the **sound or caption** have to land on?

## 2. Bring in the lessons

Go down the lesson lines in `Home.md`, the **Look here first** ones first. For each one, ask: **where does this happen in these shots?**

- **It happens.** Open the lesson and write a check in *this video's* words, with the shot and the thing.
- **It doesn't.** Leave it out. No check, and no mention.

An example. The lesson came from a car whose tires slid. The new video is a girl walking a dog past a pond.

- Right: *Shot 2: her planted shoe stays on the same paving stone until it lifts. Shot 2: the dog's four paws too, and they're smaller, so look closer.*
- Right: *Shot 5: she leans on the railing, so her hand stays on one spot of it.*
- Wrong: *Check for car tires.* There's no car.
- Wrong: *Check the ducks' feet don't slide.* They're floating, so nothing is planted. What floats bobs and drifts.

## 3. Add what your own eye worries about

For each shot, add the one thing most likely to look wrong to someone seeing it for the first time, even if no lesson covers it. The new things in a video are where the next remark comes from.

## 4. Keep the list short enough to do

**One short, rough shot** needs a two-line note and the three checks that matter most. Then build it. Don't make them wait for paperwork.

About three checks a shot at most, and around fifteen for a one-minute video. If there are more, keep the ones that are big in frame, held long, in the first three seconds, or on **Look here first**.

Each check says **where** (shot and frames), **what right looks like**, and **what wrong looks like**. "Check the animation is smooth" is not a check.

## 5. Look, properly

You can't see motion in code, and one still hides most mistakes. Look at three distances. Put pictures in the project's `checks` folder. The commands are the same on Windows, Mac and Linux.

**The whole video**, in about 30 pictures. `fps=2` suits 15 seconds; use 6 for a 5-second clip, 0.5 for a minute:

```
ffmpeg -v error -y -i video.mp4 -vf "fps=2,scale=320:-2,tile=6x5" -frames:v 1 checks/whole.png
```

**One moment, every frame**, for contacts, hits, turns and landings. This is where sliding, popping and passing through show up. `-ss` is the start in seconds:

```
ffmpeg -v error -y -ss 3.2 -i video.mp4 -vf "scale=400:-2,tile=6x4" -frames:v 1 checks/shot2-steps.png
```

**Close up on the contact**, full size, following the thing that should hold still. `crop=width:height:x:y`:

```
ffmpeg -v error -y -ss 3.2 -i video.mp4 -vf "crop=300:200:640:700,tile=6x4" -frames:v 1 checks/shot2-shoe.png
```

If the animation is made by code, **measure as well as look**. The numbers are already there:

- **Planted:** the contact point's place in the world, frame by frame. While it's down it shouldn't move.
- **Rolling:** distance travelled = turns x 2 x pi x radius.
- **Falling:** the drop grows with the square of time. Even steps look like floating.
- **Attached:** the gap between a hand and what it holds stays the same.

A number can pass while the picture fails. Eyes can turn on the right frame and still be too small to notice. So look as well, at the size people will watch it.

Check a cheap version first: low size, few samples, every second or third frame. Render in full only once the movement is right.

## 6. Write down what you found

Beside each check in the note: **ok**, **fixed**, **open** (seen, not fixed) or **can't tell**, with the frames you looked at. Never write ok for something you didn't open. Sound, voices and the feeling of the timing usually need a person, so say so.

Fix, then look again at the same frames in the final render. For a new cut, add rows and keep the old ones.
