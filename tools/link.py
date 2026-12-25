"""Lets the game read the addon right out of this folder: a change is there after a /reload, with nothing to copy.

usage, from the repository's folder:
    python tools/link.py                 finds the game by itself
    python tools/link.py "D:\\Games\\World of Warcraft\\_forever_"
    python tools/link.py --undo          takes the links out again; this folder stays as it is

It puts a link for each of the addon's two folders into the game's Interface/AddOns, and never writes over anything: where
the addon is there already, it says so and leaves it to you to take that out first.
"""
import os
import subprocess
import sys

FOLDERS = ("KinetixPVPForever", "KinetixPVPForever_Window")
HOME = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
USUAL = [r"C:\Program Files (x86)\World of Warcraft\_forever_", r"C:\Program Files\World of Warcraft\_forever_",
         r"D:\World of Warcraft\_forever_", r"D:\Games\World of Warcraft\_forever_", "/Applications/World of Warcraft/_forever_"]


def leads_to(path):
    """Where a link leads; None for what is no link, or not there."""
    try:
        its = os.readlink(path)
    except (OSError, ValueError):
        return None
    return os.path.normcase(os.path.realpath(its[4:] if its.startswith("\\\\?\\") else its))


words = [word for word in sys.argv[1:] if word != "--undo"]
undo = "--undo" in sys.argv[1:]
if any(word.startswith("-") for word in words) or len(words) > 1:
    sys.exit(__doc__)
game = words[0] if words else next((path for path in USUAL if os.path.isdir(path)), None)
if not game or os.path.basename(os.path.normpath(game)) != "_forever_" or not os.path.isdir(game):
    sys.exit("The game's folder was not found%s. Say where it is, up to and with _forever_:\n"
             '    python tools/link.py "D:\\Games\\World of Warcraft\\_forever_"' % (" there" if game else ""))
addons = os.path.join(game, "Interface", "AddOns")

pairs = [(os.path.join(addons, name), os.path.join(HOME, name)) for name in FOLDERS]
ours = [leads_to(link) == os.path.normcase(os.path.realpath(folder)) for link, folder in pairs]
if undo:
    for (link, _), its in zip(pairs, ours):
        if its:
            os.unlink(link) if os.path.islink(link) else os.rmdir(link)      # the link alone: what it leads to is not touched
        print(("taken out: " if its else "no link to this folder: ") + link)
    sys.exit()
there = [link for (link, _), its in zip(pairs, ours) if not its and os.path.lexists(link)]
if there:
    sys.exit("There already is\n    " + "\n    ".join(there) + "\nTake that out first: in the CurseForge app, if it looks after the "
             "addon on this PC, or move the folder somewhere else. Your settings and your history stay: the game keeps those apart.")
os.makedirs(addons, exist_ok=True)
for (link, folder), its in zip(pairs, ours):
    if not its and os.name == "nt":
        subprocess.run(["cmd", "/c", "mklink", "/J", link, folder], check=True, stdout=subprocess.DEVNULL)
    elif not its:
        os.symlink(folder, link, target_is_directory=True)
    print("linked: " + link)
print("Start the game, or type /reload in it. From now on it reads the addon from\n    " + HOME)
