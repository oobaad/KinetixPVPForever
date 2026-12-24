"""The addon's zip as players get it: one folder, KinetixPVPForever, with everything the .toc lists, its pictures and the changelog.

usage, from the repository's folder:
    python tools/pack.py            looks the addon's files over and makes dist/KinetixPVPForever-<version>.zip
    python tools/pack.py --check    looks them over, no more
    python tools/pack.py 2.0.1      as the first, where this is the version (for a release)
"""
import os
import re
import sys
import zipfile

NAME = "KinetixPVPForever"
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))


def read(path):
    with open(path, encoding="utf-8") as its:
        return its.read()


def one(pattern, text, what):
    found = re.search(pattern, text, flags=re.M)
    if not found:
        sys.exit("not found: " + what)
    return found.group(1)


toc = read(NAME + "/" + NAME + ".toc")
version = one(r"^## Version: (\S+)$", toc, "the version in the .toc")
wrong = []
if one(r'^ns\.VERSION = "([^"]+)"', read(NAME + "/Core.lua"), "ns.VERSION in Core.lua") != version:
    wrong.append("Core.lua and the .toc say different versions")

listed = [line.strip().replace("\\", "/") for line in toc.splitlines() if line.strip() and not line.startswith("#")]
there = sorted(os.path.relpath(os.path.join(folder, name), NAME).replace("\\", "/")
               for folder, _, names in os.walk(NAME) for name in names)
wrong += ["listed in the .toc, but not there (capital letters count): " + f for f in listed if f not in there]
wrong += ["listed in the .toc twice: " + f for f in sorted(set(listed)) if listed.count(f) > 1]
wrong += ["neither in the .toc nor something the addon has besides: " + f for f in there
          if f not in listed and not re.fullmatch(r"KinetixPVPForever\.toc|Bindings\.xml|CHANGELOG\.md|[^/]+\.tga", f)]

parts = re.split(r"^(?=## Version )", read(NAME + "/CHANGELOG.md"), flags=re.M)
news = parts[1].strip() if len(parts) > 1 else ""
if not news.startswith("## Version %s (" % version):
    wrong.append("the changelog does not begin with version " + version)
if wrong:
    sys.exit("\n".join(wrong))
print("%s %s: %d files, all as they should be" % (NAME, version, len(there)))
if sys.argv[1:] == ["--check"]:
    sys.exit()
if len(sys.argv) > 1 and sys.argv[1] != version:
    sys.exit("this is version %s, not %s" % (version, sys.argv[1]))

os.makedirs("dist", exist_ok=True)
path = "dist/%s-%s.zip" % (NAME, version)
with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as its:
    for name in there:
        its.write(NAME + "/" + name, NAME + "/" + name)
with open("dist/changelog.md", "w", encoding="utf-8", newline="\n") as its:
    its.write(news.split("\n", 1)[1].strip() + "\n")
print(path, os.path.getsize(path), "bytes")
