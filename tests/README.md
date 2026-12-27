# The tests

The addon runs here in a made-up game: plain Lua that answers the way World of Warcraft does (`madeup_game.lua`). So a whole evening of battlegrounds, a rank, a raid or a guild of five can be played through in seconds, without the game. Every name in it is made up.

GitHub runs all of them on each pull request. To run them yourself you need [Python](https://www.python.org/downloads/) and Lua 5.4. From the repository's folder:

```
python tests/run.py
```

That takes a few minutes, depending on your PC. If it can't find Lua it tells you how to get it. Only some of them, by their names:

```
python tests/run.py groups gear
```

Six are good to know when you add something:

| | |
| --- | --- |
| `structure` | the files: is each one in its `.toc`, does everything it uses exist, does a page have its name, tip and switch |
| `loading` | the window's folder: nothing of it at login, and every way of opening it works |
| `light` | memory at login, what runs while nothing happens, and how much work it is to draw each page |
| `trivial` | somebody does nothing but what's too easy for them: no challenge, no record and no line in guild chat may come of it |
| `tour` | every page of the window: each word on it, how it looks, everything under the pointer, every click, and every picture |
| `switches` | every switch in Settings: that it does something, and on which tab it stands |

- **A page reads differently because you meant it to.** `tour_pages.txt` holds every word of the pages as they were last read through, `gear_lists.txt` what Gear proposes to each class, and `macro_texts*.txt` and `macro_facts*.txt` the macros. Write them anew with `python tests/run.py --write tour` (or `gear`, or `macros`) and look at what changed in the file: that's what a player will see.
- **A page looks different.** Behind each page's name `tour_pages.txt` has five short signs: for its words (where, how big, in what color), pictures, shades, clicks and figures. If one of them changed, `lua tests/tour_test.lua KinetixPVPForever looks "runs, pve summary"` prints every piece of that page. Run it before and after your change and compare the two.
- **What's there only now and then**, like a raid that is still locked or a dungeon somebody is in right now, has its scenes in `corners_test.lua`. Add yours there.
- **What a player sees, in words.** `seen.lua` reads the window like somebody in front of it: `Seen(w).Left()`, `.Right()`, `.Click("Warsong Gulch")`, `.Tip("Honored")`. It also tells when words are cut off or lie on top of each other. `read_cards.lua` does the same for the cards. With these two a new test takes a few lines; `weeks_test.lua` is a short one to start from.
- **A new test** is found by itself if its name ends in `_test.lua`.
- **Older versions.** Some tests let this version play with older ones. They look for them in `tests/older/<version>/KinetixPVPForever` and leave out what isn't there. Any released version can be put there: `git worktree add tests/older/2.0.0 v2.0.0`.
- **A new picture** has to be one the game really has: once you've seen it in the game, add its number or path to `pictures.txt`.
- **A new call to the game** has to be added to the made-up game first, the way the game's own documentation describes it. It is strict on purpose: a call it doesn't know is an error.
