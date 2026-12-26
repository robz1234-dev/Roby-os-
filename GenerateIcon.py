#!/usr/bin/env python3
"""Génère l'icône RobyOS 1024x1024 (PNG, sans alpha) en Python pur.

Aucune dépendance : le PNG est écrit à la main (zlib + struct), donc le
script marche aussi bien en local que sur le runner macOS de GitHub
Actions (lancé en pre-build par XcodeGen, voir Project.yml).
Design original : dégradé bleu -> violet -> rose style iOS 18,
grand « R » blanc dessiné en formes, goutte cyan en accent.
"""
import math
import os
import struct
import sys
import zlib

TAILLE = 1024


def melanger(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


def fond(x, y):
    """Dégradé diagonal bleu -> violet -> rose + halo lumineux."""
    t = (x + y) / (2 * TAILLE)
    bleu = (16, 92, 235)
    violet = (122, 52, 220)
    rose = (235, 72, 160)
    if t < 0.55:
        couleur = melanger(bleu, violet, t / 0.55)
    else:
        couleur = melanger(violet, rose, (t - 0.55) / 0.45)
    # Halo doux en haut à gauche
    d = math.hypot(x - 240, y - 200) / 760.0
    halo = max(0.0, 1.0 - d) ** 2 * 0.35
    return tuple(min(255, int(c + (255 - c) * halo)) for c in couleur)


def dans_r(x, y):
    """Grand R blanc : fût vertical, boucle, jambe diagonale."""
    # Fût
    if 300 <= x <= 425 and 235 <= y <= 800:
        return True
    # Boucle (anneau rectangulaire arrondi) : extérieur moins intérieur
    if 300 <= x <= 720 and 235 <= y <= 540:
        interieur = 425 <= x <= 595 and 340 <= y <= 440
        # Coin supérieur droit arrondi
        coin = x > 620 and y < 335 and math.hypot(x - 620, y - 335) > 100
        if not interieur and not coin:
            return True
    # Jambe diagonale de (500,520) vers (730,800), épaisseur ~115
    ax, ay, bx, by = 495, 515, 725, 800
    dx, dy = bx - ax, by - ay
    t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
    px, py = ax + t * dx, ay + t * dy
    if math.hypot(x - px, y - py) <= 58:
        return True
    return False


def dans_goutte(x, y):
    """Petite goutte cyan en bas à gauche (accent Dopamine simulé)."""
    cx, cy, r = 255, 790, 62
    if math.hypot(x - cx, y - cy) <= r:
        return True
    # Pointe de la goutte
    if cy - 150 <= y <= cy and abs(x - cx) <= (y - (cy - 150)) * 0.42:
        return True
    return False


def pixel(x, y):
    if dans_r(x, y):
        # Léger dégradé vertical sur le R pour le relief
        t = y / TAILLE
        return melanger((255, 255, 255), (225, 232, 255), t)
    if dans_goutte(x, y):
        return (64, 210, 255)
    return fond(x, y)


def ecrire_png(chemin):
    lignes = []
    for y in range(TAILLE):
        ligne = bytearray(b"\x00")  # filtre None
        for x in range(TAILLE):
            ligne += bytes(pixel(x, y))
        lignes.append(bytes(ligne))
    brut = b"".join(lignes)

    def bloc(type_bloc, donnees):
        crc = zlib.crc32(type_bloc + donnees) & 0xFFFFFFFF
        return struct.pack(">I", len(donnees)) + type_bloc + donnees + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", TAILLE, TAILLE, 8, 2, 0, 0, 0)  # RGB 8 bits
    png = (b"\x89PNG\r\n\x1a\n"
           + bloc(b"IHDR", ihdr)
           + bloc(b"IDAT", zlib.compress(brut, 9))
           + bloc(b"IEND", b""))
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "wb") as f:
        f.write(png)
    print(f"Icône RobyOS écrite : {chemin} ({len(png)} octets)")


if __name__ == "__main__":
    racine = os.path.dirname(os.path.abspath(__file__))
    sortie = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
        racine, "Assets.xcassets", "AppIcon.appiconset", "icon-1024.png")
    ecrire_png(sortie)
