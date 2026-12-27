"""Every test of the addon, as many side by side as this computer has room for.

usage, from the project's folder:
    python tests/run.py                   all of them
    python tests/run.py groups gear       only these
    python tests/run.py --write tour      the pages read as they should now: writes down anew what is on them
                                              (tour; gear: what it proposes to whom; macros: their texts)

They need Lua 5.4: in the PATH, or where the environment's LUA says. The game's own Lua is older, 5.1; what that one does
not have is told of here too (strict.lua).
more:  --part 1/4      only a quarter of them, as GitHub shares them out to four computers
       --addon DIR     another folder than KinetixPVPForever, a copy to try something on
       --out DIR       where all they print is kept; --times: how long each took
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

TESTS = "tests/"
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), *[".."] * TESTS.count("/")))

# A new test needs nothing here: each file *_test.lua is found by itself. The long ones run in parts side by side: in how
# many (part.lua shares out their scenes), and about how many seconds one part takes.
PARTS = {"macros": (8, 25), "log": (3, 40), "keys": (4, 20), "groups": (4, 15), "gear": (10, 20), "pve": (4, 26),
         "seekers": (3, 30), "window": (3, 6), "wins": (2, 32), "stage": (4, 30), "tour": (8, 30)}
SECONDS = {"mates": 40, "join": 30, "fellows": 30, "people": 30, "fields": 26, "clubs": 22, "feats": 20}
WRONG = 60                                  # so many lines are shown of a test that found something
TOO_LONG = 900                              # seconds; a test that takes longer than this has got stuck


def find_lua():
    for name in (os.environ.get("LUA"), "lua5.4", "lua54", "lua"):
        its = name and shutil.which(name)
        if its and subprocess.run([its, "-v"], capture_output=True, text=True).stdout.startswith("Lua 5.4"):
            return its
    sys.exit("Lua 5.4 was not found. Get it, and open a new terminal:\n"
             "    Windows   winget install DEVCOM.Lua\n    macOS     brew install lua@5.4\n    Linux     sudo apt install lua5.4\n"
             "Or say where it is by the environment's LUA.")


def jobs_of(name, addon):
    """All there is to run of a test: { what it is called, its seconds, what Lua is told }."""
    file = TESTS + name + "_test.lua"
    if name == "evenings":                  # 300 made-up evenings
        return [("evenings %d" % (n + 1), 46, [file, addon, "25", str(n * 25 + 1)]) for n in range(12)]
    if name == "switches":
        return [("switches %d" % n, 35, [file, addon, "-", str(n)]) for n in (1, 2, 3)]
    many, each = PARTS.get(name, (1, SECONDS.get(name, 10)))
    if many == 1:
        return [(name, each, [file, addon])]
    out = [("%s %d" % (name, n), each, [TESTS + "part.lua", "%d/%d" % (n, many), file, addon]) for n in range(1, many + 1)]
    if name == "macros":                    # those for dungeons and raids
        out += [("macros for dungeons %d" % n, 24, [TESTS + "part.lua", "%d/6" % n, file, addon, "-", "pve"]) for n in range(1, 7)]
    return out


def share(jobs, part, of):
    """This part's jobs: the longest first, each to whoever has the least to do so far."""
    has, mine = [0] * of, []
    for job in jobs:
        least = has.index(min(has))
        has[least] += job[1]
        if least == part - 1:
            mine.append(job)
    return mine


def run(lua, job, out):
    """Whether it went well, what it printed, and how long it took."""
    began = time.time()
    low = {"creationflags": subprocess.BELOW_NORMAL_PRIORITY_CLASS} if os.name == "nt" else {}
    try:
        said = subprocess.run([lua, TESTS + "strict.lua"] + job[2], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, timeout=TOO_LONG, **low).stdout.decode("utf-8", "replace")
    except subprocess.TimeoutExpired as late:
        said = (late.stdout or b"").decode("utf-8", "replace") + "\nit did not come to an end in %d minutes" % (TOO_LONG // 60)
    lines = said.replace("\r", "").strip().split("\n")
    with open(os.path.join(out, job[0].replace(" ", "_") + ".txt"), "w", encoding="utf-8", newline="\n") as its:
        its.write("\n".join(lines) + "\n")
    well = ": ok (" in lines[-1] and not any(line.startswith("5.1: ") for line in lines)
    return well, lines, time.time() - began


def write(lua, names, addon):
    """What the pages of these tests look like now is as it should be: their files *.txt are written anew."""
    def files():
        return {f: open(TESTS + f, "rb").read() for f in os.listdir(TESTS) if f.endswith(".txt")}
    before = files()
    for name in names:
        for more in ([["write"], ["write", "pve"]] if name == "macros" else [["write"]]):
            subprocess.run([lua, TESTS + name + "_test.lua", addon] + more, stdin=subprocess.DEVNULL)
    new = [f for f, its in files().items() if its != before.get(f)]
    print("\nwritten anew: " + ", ".join(new) + ". Look at what changed in there (git diff %s): players will see that." % TESTS
          if new else "\nnothing is another than before")


def main():
    say = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    say.add_argument("names", nargs="*")
    for word in ("--write", "--times"):
        say.add_argument(word, action="store_true")
    say.add_argument("--part", default="1/1")
    say.add_argument("--addon", default="KinetixPVPForever")
    say.add_argument("--out")
    its = say.parse_args()

    known = sorted(f[:-len("_test.lua")] for f in os.listdir(TESTS) if f.endswith("_test.lua"))
    names = [re.sub(r"^.*/|_test(\.lua)?$", "", n.replace("\\", "/")) for n in its.names]
    odd = [n for n in names if n not in known]
    if odd or its.write and not names:
        sys.exit(("there is no test " + ", ".join(odd) if odd else "say which") + ". There are: " + " ".join(known))
    lua = find_lua()
    if its.write:
        return write(lua, names, its.addon)

    jobs = [job for name in (names or known) for job in jobs_of(name, its.addon)]
    jobs = share(sorted(jobs, key=lambda job: -job[1]), *map(int, its.part.split("/")))
    out = its.out or tempfile.mkdtemp(prefix="kinetix-tests-")
    os.makedirs(out, exist_ok=True)
    began, wrong, times = time.time(), [], []
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        for job, (well, lines, took) in zip(jobs, pool.map(lambda job: run(lua, job, out), jobs)):
            times.append((took, job[0]))
            left = [line for line in lines if line.startswith("left out: ")]
            if well:
                print("ok     %s%s" % (job[0], "  (%d left out: older versions, see older.lua)" % len(left) if left else ""), flush=True)
                continue
            wrong.append((job[0], lines))
            print("WRONG  " + job[0], flush=True)
    for name, lines in wrong:
        print("\n== " + name)
        print("\n".join(line[:600] for line in [line for line in lines if not line.startswith("left out: ")][:WRONG]))
    if its.times:
        print("\n" + "\n".join("%4d s  %s" % it for it in sorted(times, reverse=True)))
    if not wrong:
        print("\nAll %d went well, in %d seconds." % (len(jobs), time.time() - began))
        return
    looks = sorted({name.split(" ")[0] for name, lines in wrong if any("it was looked at" in line or "were looked at" in line
                    or "was read" in line or "were read" in line for line in lines)})
    print("\n%d of %d found something. All they printed is in %s" % (len(wrong), len(jobs), out))
    if looks:
        print("A page looks or reads another way. Did you mean it to? Then write that down, and look at what changed:\n"
              "    python %srun.py --write %s" % (TESTS, " ".join(looks)))
    sys.exit(1)


main()
