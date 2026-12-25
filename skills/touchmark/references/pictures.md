# Real pictures and maps

A large photograph carries a screen only when it is good. Look at every picture before you use it.

## The library

This skill carries its own pictures, all free of conditions (CC0): 56 things cut out of their photographs in `library/objects/`, and places and skies in `library/places/`. Open `library/objects.jpg` and `library/places.jpg` to see them with their file names. Copy the ones you use into the project's assets.

They are stand-ins for the user's own pictures. Say so, and say which.

- Use one kind of thing per screen, lit alike. Two or three beat ten.
- The names on the screen match the pictures: an aloe is called an aloe.
- A red bar in `objects.jpg` marks a side where the photo ended: the thing has a straight edge there. Put that side against the edge of the screen, a bar or the next field, never in the open.

## Making a cut-out

On a Mac with macOS 14 or later:

```sh
swift <skill folder>/scripts/cutout.swift photo.jpg thing.png 1100
cwebp -q 84 -alpha_q 95 thing.png -o assets/thing.webp   # if cwebp is installed
```

It finds the main thing by itself and says at which sides it is cut off. Look at the result on the field color. It works best with one thing, in focus, that doesn't touch the edge of the photo. Elsewhere, crop a round or straight-edged thing with a clip, or use the whole photo.

## Where from, when the library doesn't have it

1. **The project:** its assets, its image addresses, its API.
2. **Wikimedia Commons**, free and without a key. Ask for one page at a time and wait a second between requests:

   ```sh
   curl -sG https://commons.wikimedia.org/w/api.php -A "photo-finder/1.0" \
     -d action=query -d format=json -d generator=search -d gsrnamespace=6 -d gsrlimit=20 \
     --data-urlencode "gsrsearch=filetype:bitmap ramen bowl from above" \
     -d prop=imageinfo -d iiprop="url|size|extmetadata" -d iiurlwidth=500
   ```

   Search for the plain name of the thing. When search is busy, list a category instead (`generator=categorymembers`, `gcmtitle=Category:Ramen`, `gcmtype=file`).
3. **A museum with an open collection**, for anything old, precious or made by hand: porcelain, watches, glass, instruments, paintings. The studio photographs are sharp and the backdrops plain, so they cut out well. The Cleveland Museum of Art needs no key:

   ```sh
   curl -sG https://openaccess-api.clevelandart.org/api/artworks/ -A "photo-finder/1.0" \
     --data-urlencode "q=teapot" -d cc0 -d has_image=1 -d limit=20 \
     -d fields=title,creation_date,technique,measurements,url,images
   ```

   The record has the real year, maker, material and size. Use them on the screen instead of making some up. Look closely at old pieces: some show people in a way that hurts. Leave those out.
4. **None of these works, or there is no network:** make the number or the words the big thing, and tell the user which picture would lift the screen.

Never use a picture from a search engine, a shop or another app. Never draw a stand-in.

## Which one

- Sharp at three times the size it is shown, so 1200 px wide for 400 pt.
- One subject, soft light, true color. No text, watermark, logo or face of someone who didn't agree.
- From straight above or straight ahead when several stand together, so they look like one series.
- For a photo behind text: a calm area where the text goes. Skies, water, walls and tables work.
- Crop close. Cut out only along an edge the thing really has, such as a plate, a record or a coin.
- Words on the screen name what the picture shows. "Soft egg" needs an egg.

## Licenses

| License | Use it | Do this |
| --- | --- | --- |
| CC0, public domain | yes | note the source anyway |
| CC BY | yes | credit where the user of the app can find it |
| CC BY-SA | yes, with care | as above; the changed picture keeps this license, so tell the user |
| NC or ND, or none given | no | |

Write author, title, page, license and what you changed into `CREDITS.md`, and tell the user which pictures are placeholders for their own.

## Maps

A map in the look's colors is worth the work when the app is about a route or a place. Data from OpenStreetMap is free under its own license: "© OpenStreetMap contributors" has to show on the screen. A project that already has a map package uses that, with a style in the look's colors.

For a fixed route, fetch streets, parks and water around it once, turn them into a small file of whole meters, and draw them as three or four layers: field, parks, streets, water. Leave out names. The route is the brightest and thickest line, and what lies ahead is thinner.
