# KinetixPVPForever

## Version 3.0.0 (2026-12-27)

### Added
- New or existing instance: when you zone in, a line under the zone's name says which it is, how many bosses are dead and how long ago you left. Raids go by your lockout. In a battleground it says if the game just started, or how long it has been running. When the addon can't know, it says nothing.
- The game's group finder counts like a battleground queue. List yourself there for dungeons, raids or battlegrounds, and everyone you share with sees all of it. You see who's already up for the same thing, and if you're both alone you both get "Group up?".
- Field of Honor: say you're up for your week, on the Quests page or under "Look for a group". Players on the same week get a card. It ends by itself once your quest is done.
- Reset: a button on the card after a dungeon, once you're out and alone or the leader. The game asks you to confirm, as always.
- Time left to enter: when a battleground is ready, a bar under the game's window counts down.
- "Report a problem" also says how sharing is going: how many around you run the addon, their versions, and when they were last heard. No names.
- Everything new has its own switch in Settings.

### Changed
- A whole new window. PVP and PVE are two tabs on top, each with its own menu, and everything under a tab is about that tab only. There's a lot less on every page. The rest is one click away, or under your pointer.
- A page you open from another one has a way back at the top left.
- Summary: one row for each battleground, World PVP and Quests, with your record and your honor. In PVE, the raids for your level and the dungeons you ran last, with your gold per run. "All dungeons" has the others.
- Battlegrounds: one page each, with what a win and a loss give you, the wins to your next standing, its rewards, your marks, and who's up for it.
- Dungeons and raids: their pages show which bosses drop upgrades for you.
- Quests: the ten weeks of the Field of Honor are boxes to click. One-time quests have a page of their own.
- History: click a game or a run to see all of it at the left. If you come from a battleground's page, only its games are listed.
- Ranks: what each rank unlocks, on your character. "Your Rank Points" shows them day by day, and where they came from.
- Career: your record, your last 20 games and your kills are here now.
- Guild: your guild, your communities and your friends are three lists. Click someone to see them in their gear, with Whisper and Invite right there.
- Groups: everyone is listed under what they're up for. "Look for a group" is a page of pictures: click what you want to do.
- Gear: click a slot for the next three pieces, where they come from, and what you'd gain or lose.
- Macros: all of them at a glance, with the key each one is on.
- Settings: each tab lists what's about it, and the search finds everything. "After a game" is now "Zoning in and out".
- Names are in the game's own class colors.
- Your honor turns red when you can't hold any more.
- The dungeon emote is gone. The game doesn't let an addon do that in a dungeon, so it never worked.

### Fixed
- Dungeons: two runs in a row could count as one, or the second one's gold, loot and deaths went to the first.
- Dungeons: after a reset of the Deadmines, the Stockade or the Hall of Thanes, the next run was added to the old one.
- Dungeons: going through the wrong portal cut a run in two.
- Dungeons: with two wings in one go, each has its own time now, and both count for challenges.
- Dungeons: someone who joined after the last boss took your clear alone away.
- Dungeons: reputation from the last moments of a run was lost.
- Battlegrounds: getting into one that was already over ended your win streak.
- Groups: a player who was in a battleground when you asked to group up wasn't asked again when they came out.
- Groups: a raid that needed a tank or a healer stopped asking as soon as anyone joined.
- Groups: when the leader changed, your group was no longer up for anything.
- Groups: at login, groups that had been listed for hours came up as new.
- Groups: a full group whose leader doesn't run the addon was shown as a group of 2.
- Groups: asking to join could get lost if someone else had asked at the same time.
- World PVP: a call for help was forgotten when you reloaded, and "On my way" could turn into "wants to group up" later on.
- World PVP: when you grouped up, the card sent each of you to where the other one was. Now it just says where the others are.
- Guild chat: "Cleared" came once from every member of the group. It's one line now.
- Guild chat: clicking "Grats" in a dungeon turned the addon's guild chat off until you logged in again.
- Sharing: if you share with your friends but not with your guild, a friend who's in your guild lost you at every login.
- Sharing: changing a setting could lose what was just being sent, and after a dungeon or battleground everything went out late.
- Sharing: your communities were missing if you logged in inside a dungeon.
- Cards: with four or more new steps at once, the Legendary one could be missing.
- Cards: your own card for a step, or for a new version, was gone if a fight started right then. It comes back after the fight.
- Gear: warriors and hunters who can't dual wield yet were shown off-hand weapons.
- Gear: rewards of Alterac Valley quests you've already done were still offered.
- Gear: the two sides of Stratholme counted each other's upgrades.

## Version 2.3.2 (2026-12-24)

### Fixed
- In History, your character no longer cheers for a duel won against a lower level.
- World kill streak: kills you make on your own could be missed after you'd been in a group.

## Version 2.3.1 (2026-12-24)

### Changed
- What's trivial no longer counts. A dungeon below the level of your group's highest player gives no steps in Milestones or challenges, and no record in "Your best" on Career. Those runs are still in your History, with their gold.
- From now on, a duel or a world kill against a lower level doesn't count either.
- Dungeons in a day: only different dungeons count.
- Deathless dungeons, and the deathless streak on Career: the same dungeon counts once a day.
- World kill streak: the same player counts once a day. The streak starts over for everyone, because the addon didn't keep the levels before.
- No line in guild chat and no cheer after a trivial dungeon.

### Fixed
- Steps that came from trivial dungeons are taken back.

## Version 2.3.0 (2026-12-24)

### Added
- For anyone who wants to help on GitHub: a guide that goes step by step through adding a macro, a drop, a challenge, a setting or a whole page, a map of the code, and one command that runs every test.

### Changed
- Much lighter. While you play, only the part that logs your games and talks to your guild, communities and friends is loaded, about a quarter of what it was. The window loads the first time you open it. If you're in a fight right then, it opens as soon as the fight is over.
- Faster pages. A long history used to slow them down, and hardly does now.
- Less work after every kill, battleground and honor gain.
- The addon is two folders now, KinetixPVPForever and KinetixPVPForever_Window. CurseForge installs both by itself. If you copy them by hand, copy both.

### Fixed
- A battleground you left early could stay "In progress" on an open page until something else happened.

## Version 2.2.0 (2026-12-24)

### Added
- Summary: a gold number on each battleground, dungeon and raid shows how many of your guild, communities and friends are up for it right now. Point at it to see who. "Numbers on the Summary" in Settings turns it off.
- Career: the next rank stands at the end of your climb, and there's a line for every rank. Point at it to see how many Rank Points it still takes.
- Guild: how many Legendary steps a player has stands under their character too.
- More to click: your rank opens Ranks, your honor opens what you can buy with it, and your kills and record open Career. In PVE your item level opens Gear, and your bosses open Career. A battleground in Career opens its page.

### Changed
- Gold: shown with the game's own coins, on every page and card. With the game's colorblind mode on you get letters, like everywhere in the game.
- Groups: whoever is up for something comes first, with a gold button. Everyone else who's online is under that, one line each. The battlegrounds are in color, and at the left you see how you do alone and in a group.
- Past groups and Players: one line and one button for each player, so 15 fit instead of 10. Click someone to whisper them or add them as a friend.
- Battlegrounds, World PVP, Quests, dungeons and raids: their pages all have the same layout now.
- Summary in PVE: six dungeons in view instead of four.
- Attunements: in color, and with more of the players who are on the same one.
- History: a day shows a total only if you did more than one thing that day.
- Career: the bars start at the rank you had when your log began, and the whole table fits without scrolling.
- Ranks: Rank Points to go, wins and the day a rank opens each have a column.
- Guild: Invite and Whisper are under the character's feet, not over the helm.
- Cards: a challenge shows its own picture.

### Fixed
- Standing around in a dungeon without doing anything no longer counts as a run.

## Version 2.1.0 (2026-12-24)

### Added
- Gold per run: every dungeon and raid shows how much gold you made. It counts the coins, quest gold, and what a vendor gives for everything you looted, sold or not. It's on the card after a run, in History, on the dungeon's page and in Career, and the Summary has a column for it, so you can compare dungeons. Runs from before this version have none.
- 11 new challenges. PVP: killing blows without dying, the most damage or healing of everyone in a win, all three flags in one Warsong Gulch, a kill streak out in the world, and wins in a full group. PVE: level 60 dungeons with three players or fewer, the same alone, dungeons in a row with nobody dying, raids without a wipe, raids with half the players or fewer, and raid bosses killed with everyone alive.
- Legendary: the hardest steps of a challenge are orange. Reach one and there's a line in guild chat, and a card for everyone in your guild, communities and friends list who has this version. If a whole group gets there together, it's one line with all the names. Guild shows how many each player has.
- Settings is a new page. Everything the addon does has its own switch, and every group of them has one switch for all of it. A search finds any setting, the game's too. Defaults puts everything back.
- Settings: leave out the pages you don't use, or all of PVP or PVE.
- Settings: pick who you share with, what they see, and which lines go into guild chat.
- Settings: put the cards wherever you want them on your screen.
- The game's own Options now have an entry for the addon under AddOns. /kpp settings opens the page too.

### Changed
- Challenges are hard now, 19 of them. What only takes time is in Milestones, a list of its own on the same page. A Milestone shows you one card at its last step and tells nobody else.
- A dungeon only counts for a challenge if it's for the level of the highest player in your group, and if at least half of its bosses died.
- Your duel streak only counts players of your level or higher, and each of them once a day.
- What you had set stays as it was.
- Summary in PVE: the dungeons you've cleared come right after the raids.
- Where the old boxes went: "Result card" is under After a game, "Guild alerts" is News, "My progress" is Sharing, and "Post in guild chat" is Guild chat.

### Fixed
- Titles and names that were cut off although there was room, such as on the card after a run.
- History in PVE: a day's bosses and time now add up to its runs.
- World PVP kills are the same on the Summary and on its page.
- If you went right back into the same dungeon, your last run could end up with the players of the new one.
- Minimal view: "Your group" ran into the first name.

## Version 2.0.0 (2026-12-24)

### Added
- Two tabs at the top left: PVP and PVE. PVE turns the whole window into one for dungeons and raids. It opens next time on the tab you used last.
- Summary in PVE: every raid and dungeon for your level, how often you cleared it, your best time, how many pieces in there beat what you wear, and what's still alive this week in the raids you're saved to.
- A page for every dungeon and raid: its bosses, your kills and wipes, what each of them drops for your class and role with upgrades lit, the key or attunement it takes, and who's up for it. Click a piece to see it on your character.
- History in PVE: every run with its bosses, wipes, deaths, time, reputation, rare and epic drops, and who was with you.
- Attunements: every key and raid attunement step by step, how far you are, and who in your guild is on the same one, with a button to invite them.
- Career in PVE: every raid boss you've killed, your totals for dungeons and raids, and your best runs.
- 14 PVE challenges: dungeons, raids, playing together, and your character.
- Groups for dungeons and raids: click what you're up for and what you play. Everyone sees which roles a group still needs. If someone who fits comes up, you get a card.
- Guild in PVE: item level, roles, raid bosses and attunements of everyone who runs the addon.
- Gear in PVE: the next upgrade for every slot from dungeons, raids, quests and crafting, as tank, healer or damage. Your item level, what isn't enchanted, and your resistances.
- Macros in PVE: a list of its own for every class, with threat, healing the tank, raid marks, ready check and pull timer.
- Settings in PVE: the game's options that matter in a dungeon or raid, such as threat colors, raid frames and mouseover casting.
- After a dungeon or raid, a card shows how it went, like after a battleground.
- Guild chat: one line when a group with at least 3 of the guild clears a dungeon or raid, when you get attuned, and the first time you clear a raid. The same boxes in Settings turn them off.

### Changed
- Groups: if someone is up for something in the other tab, both tabs say so.
- Someone by themselves is now "Looking for group", a group is "Looking for more".
- Gear: a quest you've already done is no longer offered as an upgrade.
- In Settings, "Card after game" is now "Result card", "Emote after game" is "Result emote", and "My rank and gear" is "My progress".
- Sharing now also tells the others your item level, role, attunements, raid bosses, PVE challenges, and the dungeons and raids you're up for. Settings lists all of it under "My progress".

### Fixed
- Gear: some upgrades from Blackrock Depths said "Trash drop". They name who drops them now.

## Version 1.2.0 (2026-12-24)

### Added
- Challenges is its own page now: 27 of them, in five kinds. Battlegrounds, World PVP (kills in the world, in how many zones, the Gurubashi Arena and its chest, calls for help answered), Duels, Together and Season. Click one to see what's left, and who in your guild is ahead of you.
- History holds everything: every battleground, World PVP, duels and quests. Pick what you want to see at the top, and click a column to sort by it.
- Reputation: each game shows what it gave, in History, on the card after a game and on the Summary. It counts from this version on.
- Battleground pages: where you stand with its faction, how many wins to the next standing, and every reward with what it takes. Click a reward to see it on your character. Below that, who's up for it right now.
- World PVP page: which of your guild, communities and friends are fighting right now, where, and how it's going, with a button to group up. Your kills and deaths in every zone, on a map of it. Your duels, by class.
- Call for help: one click tells everyone you share with where you are, and posts it in guild chat. Whoever clicks On my way gets a pin on their map and joins your group. You can put it on a key too.
- Quests page: all ten weeks of the Field of Honor, what your marks can be turned in for, and the one-time PVP quests you still have. It shows who else is on the same week.
- Groups: every group says what it's for and how long it has been waiting. World PVP is a fifth choice under "I'm up for".
- Past groups: click a group to see everyone in it. Invite or whisper them one by one, invite them all, add someone as a friend, or see every game you played together.
- The addon tells you when a newer version is out: a button at the top right, with the address to get it. It hears that from others who have it already.
- Minimal view, a box in Settings: no characters, no paintings, just the information.
- Everyone's rank number stands next to their rank emblem.

### Changed
- Clicking a battleground on the Summary opens its page, not its history. A button there takes you to its games in History.
- Groups stand in two rows on the stage, so nobody hides behind anybody.
- Click the profile you're using to rename it.
- Sharing now also tells the others your challenges, which week of the Field of Honor you're on, and where you're fighting in the world. Settings lists all of it under "My rank and gear".

### Fixed
- Some players you grouped with were shown as an empty spot with a class symbol. Now everyone has a character, in their own gear once the addon has seen it. A stand-in of the same race and class takes the place of anyone the game can't dress, such as players of the other sex.
- The Quests row on the Summary counts what quests gave before you installed the addon too.
- A long quest name or score was cut off in some lists.

## Version 1.1.0 (2026-12-23)

### Added
- Group up: when you play alone and someone from your guild, communities or friends does too, you both get a card. If you both click Group up, the addon sends the invite and accepts it, and tells you who queues the group. It asks as soon as you talk to a battlemaster. Close the card and it won't ask about that person again until you log in next. You both need this version.
- After a game, the card shows who you know was in it but not in your group, with a button to group up. If you were in a group, One more tells the others you're in for the next one.
- When you log in, one card tells you if a group has room for you.
- Groups: Past groups lists every group you've queued with and your record together, with a button to invite them again. Players does the same for each person. Your record alone is there to compare. Both count games from this version on.
- Groups: click a group to see everyone in it side by side, in their gear.
- Guild: Challenges shows who has won 5, 10, 15, 25 and 50 battlegrounds in a row, alone and with the guild.
- Guild: members without the addon are listed too, once you've been in a group or a battleground with them.
- Right-click a name on Guild or Groups to whisper or invite.
- Guild chat: when a group with at least 3 of your guild wins a battleground, one line says so, with names. So do your win streaks of 5, 10, 15, 25 and 50. Losses are never posted.
- Alerts about someone's new rank, Exalted or win streak have a Grats button.
- When a battleground ends, your character cheers, flexes or roars if you won, and cries, kneels or shakes their head if you lost.
- History shows who queued with you. The card after a win shows your win streak.

### Changed
- "Tell the guild" names the guild members in your group. Whoever whispers you "inv" gets a card with an Invite button.
- Sharing now also tells the others your win streaks. Who you played with stays on your PC.
- Settings has two new boxes, Post guild wins and Emote after game. Post in guild chat now covers win streaks too.

### Fixed
- If your guild's chat is linked to Discord, the game doesn't let addons post in it, and those lines were lost. Now a button puts the line in your chat box, and Enter sends it.

## Version 1.0.0 (2026-12-23)

### Added
- The left side of the window is now a stage. It shows whatever you pick on the right, with your character on it.
- Gear lists the next upgrade for every slot, from PVP vendors, dungeons, raids, reputations and professions. Click a slot for its whole path, and see what each piece gives you over the one you wear.
- History: click a game to see every number from it, with your personal bests in gold. Your character cheers after a win and hangs their head after a loss.
- Ranks: click a rank to see yourself in everything it unlocks.
- When you reach a new rank, a full screen shows it and what it unlocks.
- The card after a game tells you when you set a new personal best.
- Career shows your climb through the season and where you reached each rank.
- Guild: click someone to see them in their gear. Click a column's name to sort the list by it.
- Each battleground's page shows your average wait in the queue, and your record alone and in a group. Both count games played since version 0.17.2.
- Macros: pick one and the left side says in plain words what it does and where it is on your bars.

### Changed
- The window is bigger, and every page is laid out anew: fewer sizes of text, less to read, more room.
- Summary: your overall record and last 20 games on top, then a row for each battleground, World PVP and Quests. Records are now all-time, from the game's own statistics.
- Groups is one list, with the groups you can join first.
- Basic macros all fit on the page. No more scrolling.
- All settings are on one page. Point at one and the left side explains it.
- The window comes in three sizes: 90%, 100% and 115%.
- Sharing now also tells the others whether your character is male or female, to show them right. Nothing else is new in it.

### Fixed
- Gear no longer guesses how many games a price takes.
- The Guild list was sorted by rank while its arrow stood at Rank Points.

## Version 0.17.2 (2026-12-22)

### Added
- This changelog now comes with the addon.

### Fixed
- How long you waited in the queue was never saved with your games. From now on it is. No page shows it yet.
- After a loading screen while you were queued, the card showing who else is up for that battleground could come up a second time.

## Version 0.17.1 (2026-12-22)

### Changed
- Inside a battleground, the Guild and Groups pages now say that nothing can be shared in there. Before, an empty page looked as if nobody else had the addon.

### Fixed
- If you installed the addon and typed /reload, the Guild page stayed empty until your next login or battleground. Everyone online who has the addon now shows up after a few seconds.

## Version 0.17.0 (2026-12-22)

### Added
- Career shows your record in each battleground, and has a switch between Total and Per game.
- A battleground's own page shows your reputation, your average damage or healing, whichever is more, and what a win and a loss give this week.
- Ranks shows the Rank Points each rank takes, and when the season ends once the game says so.
- Gear shows what you still need for the missing pieces of each set.
- "Replace all" on the Macros page says how many of your free macro slots it uses.

### Changed
- On the Summary, the figures stand in columns, World PVP shows its kills, and your honor says "at cap" when you can't get more. Quests count from the day your log began.
- In the History, each day shows its record, kills and deaths beside the date.
- The card after a game shows the score, your kills and your deaths. Victory is green, Defeat is red.
- You get fewer group cards. One card counts everyone who is up for a battleground, and the next one waits at least a minute.
- Your WoW communities should load by themselves. Before, you had to open the game's Communities window first.
- The Groups page says so when all your group alerts are off.

### Fixed
- After a crash or disconnect in a battleground, that game no longer gets credit for what came before it.
- Your place on the scoreboard was missing from some games.
- A quest you handed in right before a crash was missing.
- Someone who left a queue while you were in a battleground stayed on the Groups page.
- Friends of the other faction no longer cause alerts.
- The Skull mark macro took the skull off again when you pressed it twice.
- Profiles now keep mounts and every macro on your bars.
- The days ranks open are right in every time zone.

## Version 0.16.2 (2026-12-21)

### Fixed
- The game never says which battleground has the week's Call to Arms, so the addon never showed it and counted every win at 100 Rank Points. It now follows the game's own schedule: Darkspear Islands, Arathi Basin and Warsong Gulch take turns, changing every Tuesday at 8:00 server time.

## Version 0.16.1 (2026-12-21)

### Added
- Under your rank bar you see how many wins your next rank takes. Hover over it for the count in each battleground.
- Ranks shows the wins for every rank still to come.

### Changed
- When you have reached this week's maximum, the line under your rank bar says when your next rank opens.

## Version 0.16.0 (2026-12-21)

### Added
- Queue for a battleground, or click its tile on the Groups page, and a card shows who is already up for it, with one button to invite them or ask to join.
- The card says when that battleground has this week's Call to Arms.

### Changed
- Several people getting up for the same battleground make one card instead of one each. It names the first two and counts the rest.

## Version 0.15.0 (2026-12-21)

### Added
- Your WoW communities work like your guild. Members who run the addon show up on the Guild and Groups pages, and their new ranks come as cards. You both need 0.15.0 or newer.
- Each community has its own box in Settings, under Addon options, so you can leave one out.

## Version 0.14.0 (2026-12-21)

### Added
- World PVP and Quests have pages of their own. Click them on the Summary.
- When you reach a new rank, or Exalted with a battleground's faction, your guild hears about it in guild chat, and those who run the addon see a card. Both can be turned off in Settings.
- Your rank's number stands on the emblem beside your name.
- Hover over a battleground's reputation to see how much you have and what is left to the next standing.
- Three more game settings: enemy player names, lock action bars, and never adjust camera.

### Changed
- The command is /kpp.
- Wins are green and losses are red everywhere.
- Marks, honor and Rank Points show their pictures on the Summary instead of a heading.
- Profiles are safer. Deleting one asks first, a right-click renames it, and buttons that couldn't be put on a bar are named in chat.

## Version 0.13.0 (2026-12-21)

### Changed
- This is the first version named KinetixPVPForever.
- The menu is one row of words along the top.
- The Summary lists every battleground, World PVP and Quests in rows.
