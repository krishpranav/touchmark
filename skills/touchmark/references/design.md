# Finding the design

Read this before planning a screen in any framework. It decides what the screen is; the framework guide decides how to build it.

Every good screen here comes from one sentence: **one real thing shown big, in a layout people already know, in one confident look.** Most screens that read as generated break the first part. They have nothing real to show, so they decorate.

## 1. List what people came to find out

A screen is a set of answers. Before anything about looks, write down, from the request and the project:

- **Questions:** the three to five things people open this screen to find out, the most urgent first, **each with the exact words or figure that answers it.** [`categories.md`](categories.md) has them for common kinds of app.
- **Where they stand:** what this person has already said, booked, done or owes here.
- **Real:** the data this screen owns, the actions it offers, the words its users say.
- **Pictures:** photos, artwork, maps or captures that exist or can be had.
- **Missing:** facts you would have to make up. They become sample data, marked as sample, or they stay out.

## 2. Choose the real thing

Ask what people would point at if you met them where they use this app. That is the thing.

| The app is about | Show big |
| --- | --- |
| things: plants, pets, food, clothes, records, tools | the things themselves, cut out of their photographs |
| a place, a route, a delivery | a real map, or a photograph of the place |
| a time of day, weather, rest | a photograph of that sky, full screen |
| an amount: money, energy, distance, a score | the number, 110 to 240 pt, **and what it is for or comes from**: the lamp for the power bill, the loaves for the groceries, the shoes that ran it |
| words: a message, an article, a word to learn | the words, 32 pt and up, and the thing they name if it can be shown |
| people | their portrait, large, never a row of small circles |

- **A number may carry the screen** when it answers the first question and the other answers stand around it. A number with nothing around it is a poster.
- **A count is not the thing.** "4 plants", "12 words" and "3 tasks" say how many. If the app is about plants, show the plants.
- **Pictures come with this skill.** Open [`library/objects.jpg`](../library/objects.jpg): 56 things already cut out, free to use. [`library/places.jpg`](../library/places.jpg) has places and skies. What isn't there you can fetch and cut out yourself: [`pictures.md`](pictures.md).
- **Real, not drawn.** No illustration standing in for a photo, no gradient where a picture should be, no empty picture box. [`pictures.md`](pictures.md) says where free ones come from. If you can't get one, let the number or the words be the big thing.
- **Never turn data into an invented object.** No carved bowls, petals, rings of dots or landscapes made from numbers. Nobody can read them, and they look odd.
- **No fake material.** No clay, bevels, paper grain, glass or stitched edges.
- **Big means big.** It takes at least 40% of the first screen, or runs off an edge on purpose, by a tenth of its width or more. A little over the edge looks like a mistake.
- **Swap test:** put a neighboring app's name on the screen. If it still fits, the big thing is too general.

## 3. Make it an app, not a poster

The big thing makes people look. The answers make them stay. A handsome screen that leaves them asking is worse than a plain one that doesn't.

- **Every question is answered on the first screen,** without a scroll, at normal text size.
- **Each answer has the detail that makes it useful:** how long from now, how far, which door, which page. "19:30" is a time. "19:30, in 2 h 10, by the side door in Kirk Lane" is an answer.
- **An answer is a line, not its controls.** "Pick up today from 8:30" answers when. The eight times to choose from open when it is tapped, or wait further down. Buttons and chips never push the big thing off the first screen.
- **Say where the person stands, with the action beside it:** "You're down as coming", and the way to change that.
- **One line at poster size, never two,** and it runs from margin to margin. All other type is 13 to 32. Several giant lines read as a poster, a widget or a front page. Only a live session, read at arm's length, has more.
- **Something besides the pinned button can be touched:** a row that opens, a day to switch to, a person to write to.
- **Show how much, don't only write it.** Where things run, fill up or run out, each row gets a thin bar of its own, and the values stand in one column at the right edge, so people compare at a glance.
- **More answers are not more boxes.** Set them as a sentence, as rows with a hairline, or as a few facts with their names above them.

## 4. Keep the layout familiar

Take the layout for this kind of screen from [`screens.md`](screens.md). People should know where to tap before they have read a word. Surprise comes from what is shown and how large, not from where the buttons are.

Charts are the ones people know: bars, a line, rows of blocks over time. Name each row or line where it stands, with its value, so no legend is needed. One series carries the strong color. Ticks land on round values.

## 5. Choose the opening and the style

**The opening** is how the big thing sits on the first screen. Look at [`openings.jpg`](openings.jpg) and take one from [`openings.md`](openings.md). The pictures show how the big thing sits, not how much to say: your screen says as much as your questions ask.

**The style** is color, type, corners and voice. The project has a design system: use that. The person named a style: use that. Otherwise choose one of the twelve in [`styles.md`](styles.md), **starting from what the people of this world hold in their hands:** a score, a ticket, a seed packet, a sea chart, a scoreboard.

- It has to fit the subject and the moment. A bank in hot pink is a costume.
- Say in one line where the color comes from. If that line would fit any app, choose again.
- These fields are used up: near-black with one acid accent, purple to blue, cream paper with a dark serif and terracotta, pale grey with one teal, white with a blue button, a soft green for anything with leaves.

## 6. Set the scale

| Thing | Rule |
| --- | --- |
| Type | one figure or name at 50 pt or more, then a clear drop: 28 to 32, 22, 17, 13. At most three weights |
| Space | 4, 8, 12, 16, 20, 24, 32, 48. Side margin 20. Twice as much space above a group as inside it |
| Buttons | the main one 54 to 68 high, full width or nearly, near the thumb. Corners 16 to 18 |
| Rows | 48 to 56 high, split by a hairline. A card only for what can be picked up as one thing |
| Actions | one filled button per screen. An action that repeats in a list is outlined |
| Color | field, ink, softer ink, and one more. Text never wears a chart's color |
| Motion | 120 ms for a press, 220 to 280 for a change, only when something changed |

## 7. Make it crisp

These are the faults that were found and fixed in the three examples. Look for them in yours.

- **Optical margins.** Large figures carry air on their left. Shift them until the stem stands on the margin, in line with the text below.
- **Shared baselines.** A unit stands on the baseline of its figure. A price stands on the baseline of its label.
- **Touching shapes.** Two dark shapes that graze each other become one blot. Give them 6 pt, or overlap them clearly.
- **Underlines** clear the tails of y, g and p.
- **Cut-outs** follow a real edge, such as the rim of a bowl. Their shadow is soft, falls down, and is a darker shade of the field, never grey.
- **Text on a photo** stands where the photo is calm. Check the clock too: ask for light or dark status bar ink, and add shade behind the clock only when neither reads.
- **A photo and the text on it move together.** Tie both to the same edge, or on another phone the words land on the wrong part.
- **What is cut off looks meant.** At rest, the last row above a pinned bar is whole, or cut through the middle. Lists fade or stop under the clock and the bar, and never show half a button.
- **Before a picture loads,** its shape is there in a plain color. Fetch the next pictures early.
- **Digits that change** have equal widths.

## 8. Write the words last

- A heading states the fact: "The 8:14 is 6 minutes late", "€412 until Friday."
- The main number says how it compares: with a goal, with last week, or with what is usual for this person. Leave the line out while there is too little data to tell.
- A button names what happens: "Set alarm for 06:30", "Add for £14.00", not "Continue".
- An error says what failed and what to do next. It does not promise what you can't check.
- Use sentence case. No small capitals above headings, no dots or arrows holding strings together, no filler.

## 9. Have it judged

Render, look, fix what you see. Read your questions again and find each answer on the picture. Then let someone who hasn't seen the code or your reasons judge it: [`review.md`](review.md). A screen nobody else has seen is not finished.
