# Helping with KinetixPVPForever

## No code needed

- **Something's wrong?** In the addon, open Settings, click "Report a problem" and copy the text. Then [open an issue](../../issues/new/choose) and paste it in, with a few words on what happened. The text has no names in it.
- **An idea?** [Open an issue](../../issues/new/choose) too. Say what you'd like to do or see in the game, that helps more than how it should look.
- **What we can always use:**
  - a drop that's missing or wrong on a dungeon's page or in Gear
  - a macro your class or role is missing
  - upgrades in Gear you'd never wear, and why
  - anything wrong on the pages of the two new raids, the Barrow Deeps and Hyjal Summit

## Change something yourself

You need a free [GitHub account](https://github.com/signup), [GitHub Desktop](https://desktop.github.com) and any text editor.

1. **Make your own copy.** On this repository's page click **Fork**, then **Create fork**.
2. **Get it onto your PC.** In GitHub Desktop: **File > Clone repository**, pick your copy, **Clone**. If it asks what you want to use it for, choose **To contribute to the parent project**.
3. **Get it into the game.** Copy the two folders `KinetixPVPForever` and `KinetixPVPForever_Window` into `World of Warcraft\_forever_\Interface\AddOns`. If the CurseForge app looks after the addon on your PC, uninstall it there first: an update would write over your changes.
4. **Change it**, copy it over again, and type `/reload` in the game. `/console scriptErrors 1` makes the game show you any errors.
5. **Send it in.** In GitHub Desktop: write a line on what you changed, **Commit**, **Push origin**, then **Branch > Create pull request**. Your browser opens; click **Create pull request**.

GitHub then runs all the tests by itself, which takes a few minutes. Green means nothing broke. Red means a test found something: click it to see what. If a page only reads differently because you meant it to, say so in the pull request. You don't have to fix the tests for that, we'll bring them along.

Planning something big? Open an issue first, so we can talk about it before you put the work in.

<details>
<summary>Skip the copying: let the game read your copy directly</summary>

Take the addon's two folders out of `AddOns` first. Then, with [Python](https://www.python.org/downloads/) installed, run this in the repository's folder:

```
python tools/link.py
```

If it can't find the game, tell it where it is: `python tools/link.py "D:\Games\World of Warcraft\_forever_"`. From then on every change is in the game after a `/reload`. `python tools/link.py --undo` takes the links out again.
</details>

## What we keep to

- **It informs, it doesn't tell you what to do.** No advice, no scores, no guesses.
- **Less is more.** Each fact once on a page, nothing empty, nothing that says 0. Whatever needs more words goes under the pointer, and everything has something there.
- **The words players use**, and the game's own: crowd control, queue, cleared. Records look like 7–11. Wins are green, losses red.
- **For everyone.** Every class, every level, both factions.
- **Everything has a switch.** Anything new that shows, makes a sound, posts a line or does something by itself gets one in Settings. The tests fail if it has none.
- **Light.** Nothing runs while nothing happens, and the window isn't even loaded until you open it.
- **Quiet in chat.** It says nothing by itself but the few guild lines that Settings can turn off.
- **Private.** Never the names of enemy players. Whatever others can see of you has a switch in Settings under Sharing; if you share something new, give it one.
- **Our own work.** Nothing copied from other addons, not their code and not their lists. No files of the game either: its pictures and sounds are named by their path or number.
- **AI tools are fine.** We use them too. Try your change in the game before you send it in, whoever wrote it.

## For the code

[ARCHITECTURE.md](ARCHITECTURE.md) tells how the addon is put together. Reading it first saves you time. The short version:

- `KinetixPVPForever` is always there: it writes things down, talks to other players' addons and shows the cards. `KinetixPVPForever_Window` is the window, loaded when somebody opens it. The first never uses anything of the second.
- Each file says at its top what it's for. A new file needs a line in its folder's `.toc`.
- The game runs Lua 5.1. Lines are at most 125 characters long.
- Every word the player reads is in a file of one of the two `Words` folders, under a name no other file there uses.
- What's saved is listed at the top of `Core/Core.lua`. Never rename something there: players would lose it.
- What players' addons tell each other must still make sense to older versions. New things go at the end of a message, and the order of challenges, attunements and dungeons in a list never changes.
- Something the player will notice? Add a line to `KinetixPVPForever/CHANGELOG.md` under the next version.

To run the tests yourself: `python tests/run.py`. It tells you what's missing if it needs something. More in [tests/README.md](tests/README.md).

### A macro

Open your class's file in `KinetixPVPForever/Macros/Classes` and copy a line that's close to yours:

```lua
{ "stop", "Kick mouseover", 1766, At(1766, POINT, ATTACK), extra = true },
```

That's the group on the page (`stop` is Crowd control), the name (16 letters at most), the number of the ability whose picture it gets, and the text. `At` writes the usual text for one ability: whom it's for, then what happens before it. You can also write the text yourself. Put abilities in braces, by their number, and the macro works in every language:

```lua
{ "stop", "Kick my focus", 1766, "#showtooltip {1766}\n/cast [@focus,harm,nodead] {1766}", extra = true },
```

An ability's number is in the address of its page on sites like Wowhead. `extra = true` means it does more or something else than just that ability, so "Replace all" won't put it in the ability's place on somebody's bars. Everything else a line can say is explained at the top of `Macros/MacroList.lua`. What the macro does is put into words by the page itself.

### A drop

In `KinetixPVPForever_Window/Gear/DungeonDrops.lua` each line is a dungeon, who has it there, and the numbers of the items:

```lua
{ "wc", "Kresh", "6447 13245 273084" },
{ "wc", "Leaders of the Fang", "6504 6505 270018", quest = "914", side = 1 },
```

The second one is a quest reward: `quest` is the quest's number, `side` is 1 for the Horde alone and 2 for the Alliance alone. The game itself has the name, picture and stats.

What Gear suggests for PVP is picked by hand, class by class: `BEST` in `Gear/Upgrades.lua`. For dungeons and raids it goes by what each stat is worth to a role: `Gear/UpgradesPve.lua`.

### A challenge

In `KinetixPVPForever/Challenges`, `Challenges.lua` for PVP or `ChallengesPve.lua` for dungeons and raids:

1. Add a line at the **end** of `LIST`: its key and its steps. With `legend = 4` it's Legendary from the fourth step on. With `quiet = true` it's a Milestone.
2. Count it in `Reckon`. In `Challenges.lua` there are two shorter ways: `Tally` for what is in the history, `COUNTS` for the game's own statistics.
3. Give it a place in `ORDER`, a picture in `ICONS` (in `Challenges.lua`, for both), and its words in `W.FEATS` (`Words/Words.lua` or `Words/WordsPve.lua`).

A challenge takes skill. What everyone gets sooner or later is a Milestone.

What's trivial counts for neither. Leave out a run if `RunTotals.Trivial(run, key)` says so: the group has outgrown that dungeon. For duels and kills out in the world, `Log/WorldPvp.lua` already leaves out lower levels. `tests/trivial_test.lua` plays nothing but trivial things for days, asks every challenge there is, and fails if one of them moved.

If you change how a challenge counts, add `fair = "<the next version>"` to its line. Everyone's steps are then counted again, without any news about it, and numbers from players with older versions are left out until they update.

### A switch in Settings

1. Its key goes into a group of `GROUPS` in `Core/Switches.lua`.
2. Its words go into `W.SWITCHES` in `KinetixPVPForever_Window/Words/WordsSettings.lua`: a name, a short line on what it does, and in `find` other words somebody might search for. If it's about one tab only, add `half = "pvp"` or `half = "pve"`. The tests tell you if a line is too long.
3. Where the thing happens, ask first: `if ns.Wants("your:key") then`.
4. In `tests/switches_test.lua`, show that it does something. The tests fail as long as nothing tries it.

### A page

Talk to us before you make one: the menu is about full. This is a whole page, `KinetixPVPForever_Window/Pages/NotesPage.lua`:

```lua
local _, ns = ...
if not ns.NAME then return end

-- The page Notes: how much honor you have, and how many games of each battleground you've won.

local NotesPage = {}
ns.NotesPage = NotesPage
local W, Game, Style, Rows = ns.W, ns.Game, ns.Style, ns.Rows

-- What's at the left: your character, and what the page is about.
function NotesPage.Left()
    return { name = W.PAGES.notes, tone = Style.GOLD, big = ns.Thousands(Game.Honor() or 0), after = W.FIGURES.honor }
end

-- The list at the right: one row after the other. A click on a row opens that battleground's page.
function NotesPage.Right()
    local list = { Rows.Heading({ words = W.FIELDS }) }
    for _, key in ipairs(Game.FIELDS) do
        local won = Game.GamesOf(key)
        list[#list + 1] = Rows.Place({ place = key, name = Game.FieldName(key), right = won,
            Click = function() ns.Go("field", { place = key }) end,
            Tip = function() return { Game.FieldName(key), { W.WINS, won } } end })
    end
    return list
end

ns.Pages.Add(NotesPage, { key = "notes", menu = 85, side = "pvp" })
```

It also needs its line in `KinetixPVPForever_Window.toc`, its name in `W.PAGES` and its tip in `W.PAGE_TIPS` (`Words/WordsPages.lua`; for the PVE tab `W.PVE_TIPS` in `Words/WordsPagesPve.lua`), and a switch with the key `page:notes`. `tests/structure_test.lua` tells you which of them is missing.

Changed a page? `tests/tour_test.lua` goes through all of them, reads every word and everything under the pointer, notes how each one looks, and compares it with what was there before. If you meant the change, `python tests/run.py --write tour` writes it down anew.

### Where other things are

| You want to change | Look in |
| --- | --- |
| A page | `KinetixPVPForever_Window/Pages`: each file is named after its page, with `Pvp` or `Pve` at the end where the two tabs have one each |
| The two tabs, the menu and the way back | `Menu.lua` in the window's folder |
| Dungeons, raids and their bosses; attunements and keys | `Data/Dungeons.lua`, `Data/Attunements.lua` |
| What gets written down | `Log/Recorder.lua` (battlegrounds and honor), `Log/WorldPvp.lua`, `Log/Runs.lua` (dungeons and raids) |
| What it adds up to | `Totals` in both folders |
| Who's up for what, and invites | `People/Queue.lua`, `People/DungeonGroups.lua`, `People/GroupUp.lua`; the game's group finder: `People/Activity.lua` |
| What other players see of you | `People/Share.lua`, `People/SharedFigures.lua`, `People/SharePve.lua` |
| The lines in guild chat | `People/GuildChat.lua`, `Cards/Wins.lua` |
| The cards at the top of the screen | `Cards/Alerts.lua`, `Cards/ResultCard.lua` |
| The line as you zone in, the time left to enter | `Cards/Arrivals.lua`, `Cards/ReadyTime.lua` |
| Colors, sizes, rows and buttons | `Parts/Style.lua`, `Parts/Rows.lua` and `Parts/Pen.lua` in the window's folder; of the cards `Look/Look.lua` |
| The character at the left | `Stage` in the window's folder |
