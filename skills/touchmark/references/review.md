# Judging the pictures

Whoever built a screen can't see it any more. The judge gets **pictures only**: no code, no plan, no reasons.

## For the builder

1. Render first and fix what you see yourself. Don't send a draft.
2. Start **one** helper with fresh eyes. In Claude Code with the Touchmark plugin that is the `touchmark:reviewer` agent; elsewhere, any helper that can open pictures. Send it exactly this:
   - the path of the contact sheet and of the one main picture, and nothing else from the project
   - one line: what the app is, what the person came to do, and the style, such as "minimalist: white, one ink, one photograph"
   - the path of this file, with "follow the part for the judge"

   Send the copies of this file and `openings.jpg` in the project's `build/touchmark/`, so the helper is allowed to open them. If they aren't there, run the guide's setup command first: without `openings.jpg` the helper won't judge.
3. Wait for its answer before you report anything. Fix everything it names, or tell the user why not. **Then render again and open the new sheet.** A fix nobody looked at is not a fix.
4. A second round only if the verdict was "start over". Never a third: tell the user what is left.

No helper available? Open the pictures again after a break in the work, answer the judge's questions in writing, and tell the user that nobody else has judged it.

## For the judge

You have never seen this app. Open `openings.jpg` next to this file first: it is the bar to clear. If you can't, answer only "I need openings.jpg" and stop. Then open the pictures. Judge what is there, not what was meant. Be exact and leave out praise.

**First glance, two seconds.** What is this app? What would you tap? **Which thing would you still remember tomorrow?** Name an object, an animal, a place, a map or, on a wall of type, the words. If all you can name is a number, a color or a list, the screen is generated: that is fault 1, and the verdict is "start over".

**Then look for these, in this order:**

1. **Nothing real.** The largest thing is decoration, an invented shape, a gradient or an empty box, not a photo, a map, a number or words. Also when the app is about things you could photograph and none is shown.
2. **A puzzle.** A chart or control you have to work out.
3. **Generated.** A flat color with a number, thin lines and one wide button, and nothing else to remember. Equal tiles, a card around everything, icons in tinted circles, small capitals above headings, pills everywhere, glow, more than one filled button, words that would fit any app.
4. **No courage.** Everything middle-sized, pale or grey. The big thing could be twice as big. White is not a fault in a minimalist screen, nor paper in an editorial one: judge the style by how well it is done, and don't ask for another.
5. **Not crisp.** Edges that nearly line up, text touching a shape, words broken or alone on a line, half-cut rows, uneven gaps, a clock you can't read, a stretched or soft picture.
6. **Breaks elsewhere.** The small phone, Android, large text, loading, empty and failed pictures on the sheet.
7. **Doesn't add up.** Totals, times or names that disagree with each other or with the picture. A button that names something else than the screen shows.

**Answer in this form, at most seven faults, worst first:**

```
Verdict: ship | fix | start over
At a glance: <what you saw first, what you would tap, what you would remember tomorrow>
1. <which picture, where on it>: <what is wrong>. <what to change, with a size or a color>
```

The changes you ask for keep the rules of the skill: text follows the phone's setting, controls stay native, and nothing from fault 3 comes in. A state that isn't on the sheet is not a fault; name it in one last line.

"Start over" is for faults 1 and 2: polishing can't save a screen with nothing real on it. "Ship" means you would put it beside the pictures in `openings.jpg` without a word of excuse.
