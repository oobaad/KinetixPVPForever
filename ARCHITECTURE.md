# How it's put together

For anyone who wants to change something in the code. The steps for the usual changes (a macro, a drop, a challenge, a page) are in [CONTRIBUTING.md](CONTRIBUTING.md). This page tells how the pieces fit, so you know where yours goes.

## Two folders

| Folder | When it's there | What it does |
| --- | --- | --- |
| `KinetixPVPForever` | always, from login on | writes down what happens, tells other players' addons, shows the cards at the top of the screen |
| `KinetixPVPForever_Window` | from the first time the window is opened in a session | the window with all its pages |

Most of the addon is only there to be looked at, and most of the time nobody looks. So the game loads the second folder when somebody opens the window, not before. Until then it costs nothing.

**The one rule that follows: a file in the first folder never uses anything of the second.** The other way round is fine. When something outside the window wants to open it, say a click on a card, it goes through one of the doors in `Core/Loader.lua`: `ns.Toggle()`, `ns.Page("gear")`, `ns.OpenGame(number)` and so on. They load the window if it isn't there yet. In a fight they wait until it's over, because the game stops scripts that take too long during one.

What's saved belongs to the first folder. All of it is listed, with what it means, at the top of `Core/Core.lua`.

## What's in them

**`KinetixPVPForever`**:

| Folder | What's in there |
| --- | --- |
| `Core` | what every file leans on; the switches; the typed command, the key and the minimap button; the doors to the window |
| `Words` | every word the cards and messages say |
| `Game` | everything asked of the game: honor, ranks, places, gear, mounts, action bars, the game's settings |
| `Look` | pictures, colors, text sizes, tooltips, plates to click |
| `Data` | lists of facts: dungeons and bosses, attunements, PVP quests, roles |
| `Log` | writing things down: games, kills, quests, duels, runs, prices |
| `Totals` | what the entries add up to, as far as cards and messages need it |
| `Challenges` | what the challenges are and how far the player is |
| `People` | everything about others: sharing, queues, groups, guild chat, fights in the world |
| `Cards` | what comes up at the top of the screen |
| `Macros` | the macros, a file for each class |

**`KinetixPVPForever_Window`**:

| Folder | What's in there |
| --- | --- |
| (top) | `Start.lua` joins it to the first folder; `Window.lua` is the window, `Menu.lua` its two tabs, the menu under each, and the way back |
| `Words` | every word of the pages |
| `Totals` | what the pages add up, and how they write dates |
| `Macros`, `Gear` | what a macro does in plain words; what there is to wear and where it comes from |
| `Parts` | what pages are built from: rows and headings, the list they stand in, buttons, fields to write in, a question |
| `Stage` | the left of the window: the painting, the character and whoever stands with them, and what's written there |
| `Pages` | the pages, each a file of its own |

Each file says at its top what it's for. That's the best place to start reading.

## How the files talk

All of them share one table, `ns`. Every file begins with `local _, ns = ...` and puts one table of its own in there, named like the file: `ns.Queue` is made in `Queue.lua`. (A few only add to somebody else's: `ChallengesPve.lua` to `ns.Challenges`, the word files to `ns.W`.) In the window's files a second line follows, `if not ns.NAME then return end`. It keeps them quiet when the two folders are of different versions, right after an update.

The game reads the files in the order of the `.toc`. While a file is being read it can only use what stands before it. Inside its functions it can use everything. The order also decides who hears of an event first when several files listen to it. So the list isn't sorted by folder: put a new file after the last one it needs, and leave the rest as it is.

What you'll meet everywhere, all from `Core.lua`:

| | |
| --- | --- |
| `ns.On({ "EVENT" }, fn)` | calls `fn(event, ...)` when the game tells of that event |
| `ns.Changed()` | say this after you changed something in the log |
| `ns.OnChange(fn)` | calls `fn` whenever somebody said so |
| `ns.Soon(fn)` | calls `fn` once in the next frame, however often you ask until then |
| `ns.After(seconds, fn)` | calls `fn` later |
| `ns.Script(frame, "OnClick", fn)` | in place of `SetScript`: an error in `fn` is kept for "Report a problem" |
| `ns.Wants("key")` | whether a switch in Settings is on |
| `ns.Attempt(...)` | for calls the game may forbid: once it says no, it isn't tried again |

Ask the game through `Game/Game.lua` where you can. A call that's missing, fails or gives a hidden value comes back as `nil` there, never as an error. Hidden ("secret") values must not be compared or shown; `ns.Number(value)` turns them into `nil`.

## The way of a figure

You win a battleground:

1. The game sends its events. `Log/Recorder.lua` hears them and writes an entry: which battleground, how it ended, the honor, the score. What an entry can hold is at the top of `Log/History.lua`.
2. It says `ns.Changed()`.
3. `Cards/ResultCard.lua` shows the card once you're back in the world. `People/Share.lua` tells your guildmates' addons. `Challenges/Challenges.lua` looks whether a step was reached.
4. If the window is open, the page in view is drawn again. It asks `Totals/PageTotals.lua` for its figures, which adds up the entries.

Figures are never saved twice: only the entries are, and everything else is added up from them. So a new figure on a page works for all that was written down before, too.

**What's trivial stays in the history, but nothing makes a fuss about it.** A run through a dungeon the group has outgrown has its row in History and its card at the end, with the gold. It's no step of a challenge, no record on Career and no line in guild chat. The one place that says what's trivial is `RunTotals.Trivial` in `Totals/RunTotals.lua`. Whatever you add that counts, praises or tells others asks it first.

## A page

The window has two tabs, PVP and PVE, and each has its own menu. Whatever stands under a tab is about that tab alone. `Pages/Pages.lua` is the register. Each page says there what it is, in its own last line:

```lua
ns.Pages.Add(MyPage, { key = "mine", menu = 45 })
```

The window and its menu go by that alone, no other file knows the pages by name. With `side = "pvp"` or `"pve"` it's in one tab only. With `under = "summary"` in place of `menu` it has no word in the menu and is opened from the Summary, with a way back.

A page doesn't build frames. It says what is to be seen, and the shared parts draw it:

| | |
| --- | --- |
| `Left(here)` | what's at the left: a painting or the character, a name, one large figure, a few small ones, a button (`Stage/Stage.lua`) |
| `Right(here)` | the list at the right: a table of rows, made with `Rows.Heading`, `Rows.Place`, `Rows.Person` and so on (`Parts/Rows.lua`, `Parts/Column.lua`) |

Both are asked again each time something changed while the page is in view, so they always say how it is now. `here` is a table of the page's own for this visit. Keep in it what the player picked: `here.pick = name`, then `ns.Redraw()`. When they come back to the page by the way back, it's all as they left it.

`ns.Go("gear", { slot = 5 })` opens another page on top of this one. A word in braces, `"6 {of} 9"`, is written small and dim. The colors and sizes are in `Parts/Style.lua`. Use what's there and your page looks like the others.

**What's shown stands in the same order every time.** Lua's `pairs` goes through a table in no order at all, so sort what you got from it before you show it, down to the last tie.

## Other players' addons

They talk over the game's hidden addon messages (`People/Share.lua`). Nothing of it shows in chat. A message has a letter for its kind and is at most 255 characters long. Others may run an older version, so:

- New things go at the **end** of a message. Older versions stop reading before them.
- A new kind of message gets a new letter. Older versions leave out what they don't know.
- Challenges, attunements and dungeons are told by their place in the list. **Never change that order**, only add at the end.

## Keeping it light

- **Nothing runs while nothing happens.** No `OnUpdate`, unless something is moving on the screen right now, and it takes itself away afterwards. No timers that go round and round.
- **Listen to as few events as you can.** Some come many times a second in a fight.
- **What only the window needs goes into the window's folder**, words and lists too.
- **Long lists are only taken apart when somebody asks for them** (`Data/Dungeons.lua`, `Data/Attunements.lua`), and a class's macros are only there for that class.
- **What takes a walk through the whole history is kept until something changes** (`Kept` in `Totals/PageTotals.lua`). If you get a table from there, read it, don't change it.
- **A row of a long list is only drawn as it comes into view.** So put the work into the row's `Draw` or `Tip`, not into making the row.
- **What the game says once and for all is asked for once**, like the level an item needs (`Game/Character.lua`).

`tests/light_test.lua` watches over this. It fails when the addon needs much more memory than it did, leaves something running, listens to an event that comes all the time, or needs far more work to draw a page, also for someone who has played for a year. To see all the figures:

```
lua tests/light_test.lua KinetixPVPForever show
```

## Reading the comments

"He" in the comments is the player's character, whoever that is, and "the log" is everything written down about him. "Half" is one of the window's two tabs, PVP or PVE, with all that's under it. The "stage" is the left of the window, a "card" what comes up at the top of the screen, a "run" one time through a dungeon or raid.
