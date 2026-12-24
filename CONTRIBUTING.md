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
3. **Get it into the game.** Copy the folder `KinetixPVPForever` that has the many `.lua` files in it into `World of Warcraft\_forever_\Interface\AddOns`. If the CurseForge app looks after the addon on your PC, uninstall it there first: an update would write over your changes.
4. **Change it**, copy it over again, and type `/reload` in the game. `/console scriptErrors 1` makes the game show you any errors.
5. **Send it in.** In GitHub Desktop: write a line on what you changed, **Commit**, **Push origin**, then **Branch > Create pull request**. Your browser opens; click **Create pull request**.

GitHub then runs all the tests by itself, which takes a few minutes. Green means nothing broke. Red means a test found something: click it to see what. If a page only reads differently because you meant it to, say so in the pull request. You don't have to fix the tests for that, we'll bring them along.

Planning something big? Open an issue first, so we can talk about it before you put the work in.

<details>
<summary>Skip the copying: let the game read your copy directly (Windows)</summary>

Take the addon's folder out of `AddOns` first, then run this in PowerShell with your own two paths:

```powershell
New-Item -ItemType Junction -Path "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\KinetixPVPForever" -Target "C:\Users\You\Documents\GitHub\KinetixPVPForever\KinetixPVPForever"
```

From then on every change is in the game after a `/reload`.
</details>

## What we keep to

- **It informs, it doesn't tell you what to do.** No advice, no scores, no guesses.
- **Less is more.** Each fact once on a page, nothing empty, nothing that says 0. Whatever needs more words goes under the pointer, and everything has something there.
- **The words players use**, and the game's own: crowd control, queue, cleared. Records look like 7–11. Wins are green, losses red.
- **For everyone.** Every class, every level, both factions.
- **Everything has a switch.** Anything new that shows, makes a sound, posts a line or does something by itself gets one in `Switches.lua`. The tests fail if it has none.
- **Quiet in chat.** It says nothing by itself but the few guild lines that Settings can turn off.
- **Private.** Never the names of enemy players. Whatever others can see of you has a switch in Settings under Sharing; if you share something new, give it one.
- **Our own work.** Nothing copied from other addons, not their code and not their lists. No files of the game either: its pictures and sounds are named by their path or number.
- **AI tools are fine.** We use them too. Try your change in the game before you send it in, whoever wrote it.

## For the code

- The game runs Lua 5.1. Lines are at most 125 characters long.
- Each file says at its top what it's for. All of them share one table, `ns`. A file can only use what stands before it in `KinetixPVPForever.toc`.
- Every word the player reads is in `Words.lua`, `WordsPve.lua` or `WordsSettings.lua`.
- What's saved is listed at the top of `Core.lua`. Never rename something there: players would lose it.
- What players' addons tell each other (`Share.lua`) must still make sense to older versions. New things go at the end of a message, and the order of challenges, attunements and dungeons in a list never changes.
- Something the player will notice? Add a line to `CHANGELOG.md` under the next version.

### What's where

| You want to change | Look in |
| --- | --- |
| A word | `Words.lua`, `WordsPve.lua`, `WordsSettings.lua` |
| A macro | `MacroList.lua`; what a macro says it does: `MacroTell.lua` |
| Upgrades and drops, PVP | `Paths.lua` (the choices), `Wares.lua` and `Rewards.lua` (the vendors) |
| Upgrades and drops, PVE | `Drops.lua` (who drops what), `Spoils.lua` (what counts for each role) |
| Dungeons, raids and their bosses | `Dungeons.lua` |
| Attunements and keys | `Keys.lua` |
| Challenges | `Feats.lua` (PVP), `Trials.lua` (PVE) |
| What gets recorded | `Record.lua` (battlegrounds, honor), `Wild.lua` (out in the world), `Runs.lua` (dungeons and raids) |
| What it adds up to | `Totals.lua`, `Mates.lua`, `Count.lua` |
| Who's up for what, invites | `Queue.lua`, `Seek.lua`, `Join.lua` |
| What goes to other players | `Share.lua`, `Telling.lua`, `Delve.lua`; guild chat: `Speak.lua`, `Wins.lua` |
| Settings | `Switches.lua` (the addon's own), `Options.lua` (the game's), `Profiles.lua` |
| Colors, sizes, buttons | `Look.lua`, `Art.lua` |
| The character at the left | `Stage.lua`, `Figure.lua`, `Moves.lua` |
| Cards at the top of the screen | `Call.lua`, `Card.lua` |

| Page | PVP | PVE |
| --- | --- | --- |
| Summary | `Summary.lua` | `Overview.lua` |
| A battleground, World PVP, Quests; a dungeon or raid | `Ground.lua`, `Outside.lua`, `Quests.lua` | `Lair.lua` |
| History | `Days.lua`, `Match.lua` | `Journal.lua` |
| Ranks; Attunements | `Ranks.lua` | `Attune.lua` |
| Career | `Career.lua` | `Deeds.lua` |
| Both halves | `Challenges.lua`, `People.lua` (Guild), `Groups.lua`, `Gear.lua`, `Macros.lua`, `Settings.lua` | the same |

How the tests work and how to run them yourself: [tests/README.md](tests/README.md).
