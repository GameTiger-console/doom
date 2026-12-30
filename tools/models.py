"""Write the 3D model of the Doom icon as an OBJ file, built from cubes.

Usage: models.py
"""
import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR / "sdk" / "tools"))
from objmodel import Model, write  # noqa: E402

OUTPUT_DIR = ROOT_DIR / "assets" / "models"

DOOM = [a + "." + b + "." + b + "." + c for a, b, c in zip(
    ["####.", "#####", "##.##", "##.##", "##.##", "##.##", "##.##", "##.##", "#####", "####.", "##...", "#....", "#...."],
    [".###.", "#####", "##.##", "##.##", "##.##", "##.##", "##.##", "##.##", "#####", ".###.", ".....", ".....", "....."],
    ["##...##", "###.###", "#######", "#######", "##.#.##", "##...##", "##...##", "##...##", "##...##", ".#...##", ".....##", "......#", "......#"])]


def doom():
    """The letters of the logo: steel in front, glowing sides, and long outer legs"""
    m = Model()
    steel = [0xc4d4e8, 0xa9bdd8, 0x8fa6c8, 0x7890b8, 0x6680aa, 0x5c749c, 0x6680aa, 0x7890b8, 0x8fa6c8, 0xa9bdd8, 0x8fa6c8, 0x7890b8, 0x6680aa]
    fire = [0xffd84a, 0xffc83c, 0xffb42e, 0xff9c24, 0xff841e, 0xf56c1a, 0xe85818, 0xd84616, 0xc83814, 0xb42c12, 0xa42410, 0x941e10, 0x841a10]
    for j, row in enumerate(DOOM):
        for i, ch in enumerate(row):
            if ch == "#":
                m.box(i, len(DOOM) - 1 - j, 0, 1, 1, 4, fire[j]).box(i, len(DOOM) - 1 - j, 4, 1, 1, 1, steel[j])
    return m


if __name__ == "__main__":
    write(OUTPUT_DIR, "doom", doom())
