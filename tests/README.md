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

Four are good to know when you add something:

| | |
| --- | --- |
| `structure` | the files: is each one in its `.toc`, does everything it uses exist, does a page have its name, tip and switch |
| `loading` | the window's folder: nothing of it at login, and every way of opening it works |
| `light` | memory at login, what runs while nothing happens, and how much work it is to draw each page |
| `trivial` | somebody does nothing but what's too easy for them: no challenge, no record and no line in guild chat may come of it |

- **A page looks different because you meant it to.** The files `*_shape.txt`, `macro_texts*.txt` and `pve_pages.txt` hold what the pages looked like when they were last read through. Write them anew with `python tests/run.py --write groups` and look at what changed in the file: that's what a player will see.
- **A new test** is found by itself if its name ends in `_test.lua`.
- **Older versions.** Some tests let this version play with older ones. They look for them in `tests/older/<version>/KinetixPVPForever` and leave out what isn't there. Any released version can be put there: `git worktree add tests/older/2.0.0 v2.0.0`.
- **A new picture** has to be one the game really has: once you've seen it in the game, add its number or path to `pictures.txt`.
- **A new call to the game** has to be added to the made-up game first, the way the game's own documentation describes it. It is strict on purpose: a call it doesn't know is an error.
