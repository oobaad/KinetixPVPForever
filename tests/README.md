# The tests

The addon runs here in a made-up game: plain Lua that answers the way World of Warcraft does (`madeup_game.lua`). So a whole evening of battlegrounds, a rank, a raid or a guild of five can be played through in seconds, without the game. Every name in it is made up.

GitHub runs all of them on each pull request. To run them yourself you need Lua 5.4, and Bash, which comes with Git for Windows. From the repository's folder:

```
bash tests/run.sh
```

One alone, for example the Groups page:

```
lua tests/groups_test.lua KinetixPVPForever
```

- **A page changed because you meant it to.** The files `*_shape.txt` and `pve_pages.txt` hold what the pages looked like when they were last read through. Run that test with `write` (`lua tests/groups_test.lua KinetixPVPForever write`) and look at what changed in the file: that's what a player will see.
- **Older versions.** Some tests let this version play with older ones. They look for them in `tests/older/<version>/KinetixPVPForever` and leave out what isn't there. Any released version can be put there: `git worktree add tests/older/2.0.0 v2.0.0`.
- **A new picture** has to be one the game really has: once you've seen it in the game, add its number or path to `pictures.txt`.
- **A new call to the game** has to be added to the made-up game first, the way the game's own documentation describes it. It is strict on purpose: a call it doesn't know is an error.
