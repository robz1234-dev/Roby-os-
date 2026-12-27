#!/usr/bin/env python3
"""Génère les icônes d'apps RobyOS (artworks originaux, style iOS 18).

Python pur, aucune dépendance : marche en local et sur le runner macOS
GitHub Actions (pre-build XcodeGen, voir Project.yml). Le connecteur
GitHub ne poussant que du texte, les PNG sont régénérés à chaque build
dans Assets.xcassets/<Nom>.imageset/.

Usage :
  python3 GenerateIcons.py                 # génère les imagesets
  python3 GenerateIcons.py --contact out.png
"""
import json
import math
import os
import struct
import sys
import zlib

S = 360  # taille d'une icône (60 pt @3x = 180, marge retina)


def melanger(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


class Toile:
    def __init__(self, haut, bas):
        self.px = []
        for y in range(S):
            t = y / S
            base = melanger(haut, bas, t)
            ligne = bytearray()
            for x in range(S):
                # halo lumineux haut-gauche + reflet glossy en haut
                d = math.hypot(x - S * 0.28, y - S * 0.10) / (S * 0.95)
                halo = max(0.0, 1.0 - d) ** 2 * 0.28
                gloss = max(0.0, 1.0 - y / (S * 0.42)) * 0.10
                f = halo + gloss
                ligne += bytes(min(255, int(c + (255 - c) * f)) for c in base)
            self.px.append(ligne)

    def melanger_pixel(self, x, y, couleur, alpha):
        if alpha <= 0 or not (0 <= x < S and 0 <= y < S):
            return
        i = x * 3
        ligne = self.px[y]
        for k in range(3):
            ligne[i + k] = int(ligne[i + k] * (1 - alpha) + couleur[k] * alpha)

    def forme(self, boite, sdf, couleur, couleur_bas=None):
        """Dessine une forme définie par sa distance signée (coord. 0..1)."""
        x0, y0, x1, y1 = (int(v * S) for v in boite)
        for y in range(max(0, y0), min(S, y1)):
            v = (y + 0.5) / S
            for x in range(max(0, x0), min(S, x1)):
                u = (x + 0.5) / S
                d = sdf(u, v) * S
                alpha = max(0.0, min(1.0, 0.5 - d))
                if alpha > 0:
                    c = melanger(couleur, couleur_bas, v) if couleur_bas else couleur
                    self.melanger_pixel(x, y, c, alpha)

    def polygone(self, points, couleur, couleur_bas=None):
        ys = [p[1] for p in points]
        for y in range(max(0, int(min(ys) * S)), min(S, int(max(ys) * S) + 1)):
            v = (y + 0.5) / S
            croisements = []
            for i in range(len(points)):
                x_a, y_a = points[i]
                x_b, y_b = points[(i + 1) % len(points)]
                if (y_a <= v < y_b) or (y_b <= v < y_a):
                    croisements.append(x_a + (v - y_a) / (y_b - y_a) * (x_b - x_a))
            croisements.sort()
            c = melanger(couleur, couleur_bas, v) if couleur_bas else couleur
            for i in range(0, len(croisements) - 1, 2):
                for x in range(int(croisements[i] * S), int(croisements[i + 1] * S) + 1):
                    self.melanger_pixel(x, y, c, 1.0)


# --- distances signées (coordonnées normalisées 0..1) ---

def cercle(cx, cy, r):
    return lambda u, v: math.hypot(u - cx, v - cy) - r


def anneau(cx, cy, r, ep):
    return lambda u, v: abs(math.hypot(u - cx, v - cy) - r) - ep / 2


def rrect(cx, cy, lx, ly, rayon):
    def sdf(u, v):
        qx = abs(u - cx) - (lx / 2 - rayon)
        qy = abs(v - cy) - (ly / 2 - rayon)
        return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - rayon
    return sdf


def capsule(ax, ay, bx, by, ep):
    def sdf(u, v):
        dx, dy = bx - ax, by - ay
        t = max(0.0, min(1.0, ((u - ax) * dx + (v - ay) * dy) / (dx * dx + dy * dy)))
        return math.hypot(u - (ax + t * dx), v - (ay + t * dy)) - ep / 2
    return sdf


def ellipse(cx, cy, rx, ry, angle=0.0):
    ca, sa = math.cos(angle), math.sin(angle)
    def sdf(u, v):
        du, dv = u - cx, v - cy
        x = du * ca + dv * sa
        y = -du * sa + dv * ca
        k = math.hypot(x / rx, y / ry)
        return (k - 1) * min(rx, ry)
    return sdf


def boite_autour(cx, cy, r):
    return (cx - r, cy - r, cx + r, cy + r)


BLANC = (255, 255, 255)
NOIR = (18, 18, 22)


def icone_notes(t):
    t.forme((0, 0, 1, 0.30), rrect(0.5, 0.15, 1.02, 0.32, 0.01), (255, 204, 0), (255, 170, 0))
    for i, y in enumerate((0.48, 0.62, 0.76)):
        t.forme((0.14, y - 0.03, 0.86, y + 0.03),
                capsule(0.20, y, 0.80 - i * 0.10, y, 0.035), (190, 190, 198))


def icone_calculatrice(t):
    t.forme((0.16, 0.14, 0.84, 0.34), rrect(0.5, 0.24, 0.62, 0.17, 0.04), (70, 70, 78))
    t.forme((0.55, 0.18, 0.80, 0.30), capsule(0.60, 0.24, 0.75, 0.24, 0.045), BLANC)
    for ligne in range(3):
        for col in range(4):
            cx, cy = 0.26 + col * 0.16, 0.47 + ligne * 0.16
            c = (255, 149, 0) if col == 3 else (120, 120, 130)
            t.forme(boite_autour(cx, cy, 0.07), cercle(cx, cy, 0.055), c)


def icone_horloge(t):
    t.forme(boite_autour(0.5, 0.5, 0.40), cercle(0.5, 0.5, 0.38), BLANC, (225, 228, 235))
    for i in range(12):
        a = i * math.pi / 6
        x1, y1 = 0.5 + 0.30 * math.sin(a), 0.5 - 0.30 * math.cos(a)
        x2, y2 = 0.5 + 0.345 * math.sin(a), 0.5 - 0.345 * math.cos(a)
        t.forme((min(x1, x2) - 0.03, min(y1, y2) - 0.03, max(x1, x2) + 0.03, max(y1, y2) + 0.03),
                capsule(x1, y1, x2, y2, 0.028), NOIR)
    t.forme((0.42, 0.30, 0.58, 0.58), capsule(0.5, 0.5, 0.5, 0.34, 0.045), NOIR)
    t.forme((0.44, 0.44, 0.72, 0.58), capsule(0.5, 0.5, 0.66, 0.55, 0.04), NOIR)
    t.forme((0.44, 0.28, 0.60, 0.58), capsule(0.5, 0.56, 0.56, 0.32, 0.016), (255, 149, 0))
    t.forme(boite_autour(0.5, 0.5, 0.05), cercle(0.5, 0.5, 0.032), (255, 149, 0))


def icone_meteo(t):
    t.forme(boite_autour(0.36, 0.34, 0.24), cercle(0.36, 0.34, 0.20), (255, 214, 64), (255, 170, 0))
    for cx, cy, r in ((0.42, 0.62, 0.20), (0.62, 0.58, 0.17), (0.55, 0.70, 0.19)):
        t.forme(boite_autour(cx, cy, r + 0.02), cercle(cx, cy, r), BLANC, (215, 232, 250))
    t.forme((0.22, 0.58, 0.82, 0.86), rrect(0.52, 0.72, 0.56, 0.24, 0.12), BLANC, (215, 232, 250))


def icone_photos(t):
    couleurs = [(255, 59, 48), (255, 149, 0), (255, 204, 0), (52, 199, 89),
                (0, 199, 190), (0, 122, 255), (175, 82, 222), (255, 45, 146)]
    for i, c in enumerate(couleurs):
        a = i * math.pi / 4
        cx, cy = 0.5 + 0.17 * math.sin(a), 0.5 - 0.17 * math.cos(a)
        t.forme(boite_autour(cx, cy, 0.24), ellipse(cx, cy, 0.085, 0.20, -a), c)


def icone_safari(t):
    t.forme(boite_autour(0.5, 0.5, 0.42), cercle(0.5, 0.5, 0.40), BLANC, (220, 235, 255))
    t.forme(boite_autour(0.5, 0.5, 0.42), anneau(0.5, 0.5, 0.385, 0.03), (0, 110, 240))
    for i in range(12):
        a = i * math.pi / 6
        x, y = 0.5 + 0.335 * math.sin(a), 0.5 - 0.335 * math.cos(a)
        t.forme(boite_autour(x, y, 0.04), cercle(x, y, 0.016), (120, 140, 165))
    t.polygone([(0.68, 0.32), (0.55, 0.55), (0.45, 0.45)], (255, 59, 48))
    t.polygone([(0.32, 0.68), (0.45, 0.45), (0.55, 0.55)], (200, 205, 215))


def icone_messages(t):
    t.forme((0.12, 0.16, 0.88, 0.78), ellipse(0.5, 0.47, 0.36, 0.29), BLANC, (230, 250, 235))
    t.polygone([(0.28, 0.68), (0.24, 0.88), (0.48, 0.72)], BLANC)


def icone_reglages(t):
    def engrenage(u, v):
        du, dv = u - 0.5, v - 0.5
        r = math.hypot(du, dv)
        seuil = 0.30 + 0.055 * (1 if math.cos(8 * math.atan2(dv, du)) > 0.25 else -0.4)
        return r - seuil
    t.forme(boite_autour(0.5, 0.5, 0.40), engrenage, (88, 90, 98), (52, 54, 60))
    t.forme(boite_autour(0.5, 0.5, 0.22), cercle(0.5, 0.5, 0.20), (150, 153, 162), (110, 113, 122))
    t.forme(boite_autour(0.5, 0.5, 0.11), cercle(0.5, 0.5, 0.095), (60, 62, 68))


def icone_telephone(t):
    # combiné stylisé : arc épais + deux extrémités
    def arc(u, v):
        du, dv = u - 0.5, v - 0.52
        r = math.hypot(du, dv)
        ang = math.degrees(math.atan2(-dv, du))
        if not (-215 <= ang <= 35):
            return 1.0
        return abs(r - 0.27) - 0.075
    t.forme((0.08, 0.08, 0.92, 0.92), arc, BLANC, (225, 250, 230))
    t.forme((0.14, 0.52, 0.42, 0.86), rrect(0.28, 0.69, 0.20, 0.26, 0.07), BLANC)
    t.forme((0.58, 0.52, 0.86, 0.86), rrect(0.72, 0.69, 0.20, 0.26, 0.07), BLANC)


def goutte(cx, cy, r):
    def sdf(u, v):
        d = math.hypot(u - cx, v - (cy + r * 0.35)) - r
        # pointe triangulaire au-dessus
        if v < cy + r * 0.35:
            largeur = max(0.0, (v - (cy - r * 1.55))) * 0.62
            d = min(d, abs(u - cx) - largeur) if v > cy - r * 1.55 else d
        return d
    return sdf


def icone_dopamine(t):
    t.forme((0.24, 0.08, 0.76, 0.92), goutte(0.5, 0.52, 0.24), (64, 210, 255), (150, 80, 255))
    t.forme(boite_autour(0.42, 0.62, 0.10), ellipse(0.42, 0.62, 0.045, 0.085, 0.5), (255, 255, 255))


def icone_tweaks(t):
    t.forme((0.30, 0.10, 0.86, 0.72), capsule(0.72, 0.20, 0.44, 0.52, 0.13), (255, 190, 90), (220, 130, 40))
    t.forme((0.34, 0.42, 0.62, 0.68), capsule(0.54, 0.46, 0.40, 0.60, 0.15), (200, 205, 215))
    t.polygone([(0.44, 0.56), (0.30, 0.82), (0.52, 0.70)], (64, 210, 255))
    t.forme(boite_autour(0.30, 0.84, 0.09), ellipse(0.30, 0.85, 0.11, 0.045), (64, 210, 255))


def icone_musique(t):
    t.forme((0.40, 0.16, 0.82, 0.86), capsule(0.72, 0.20, 0.72, 0.68, 0.055), BLANC)
    t.forme((0.40, 0.14, 0.82, 0.36), capsule(0.47, 0.30, 0.72, 0.20, 0.10), BLANC)
    t.forme((0.40, 0.16, 0.55, 0.86), capsule(0.47, 0.30, 0.47, 0.78, 0.055), BLANC)
    t.forme(boite_autour(0.38, 0.78, 0.16), ellipse(0.38, 0.78, 0.13, 0.10, -0.35), BLANC)
    t.forme(boite_autour(0.63, 0.68, 0.16), ellipse(0.63, 0.68, 0.13, 0.10, -0.35), BLANC)


def icone_appstore(t):
    t.forme((0.16, 0.14, 0.56, 0.86), capsule(0.50, 0.20, 0.24, 0.78, 0.11), BLANC)
    t.forme((0.44, 0.14, 0.84, 0.86), capsule(0.50, 0.20, 0.76, 0.78, 0.11), BLANC)
    t.forme((0.26, 0.54, 0.74, 0.70), capsule(0.33, 0.62, 0.67, 0.62, 0.10), BLANC)


def icone_sante(t):
    def coeur(u, v):
        x, y = (u - 0.5) * 2.6, (0.54 - v) * 2.6
        return ((x * x + y * y - 0.55) ** 3 - x * x * y ** 3) * 0.35
    t.forme((0.10, 0.12, 0.90, 0.90), coeur, (255, 45, 85), (215, 20, 60))
    t.forme((0.22, 0.40, 0.80, 0.62),
            lambda u, v: min(capsule(0.26, 0.52, 0.42, 0.52, 0.035)(u, v),
                             capsule(0.42, 0.52, 0.50, 0.42, 0.035)(u, v),
                             capsule(0.50, 0.42, 0.58, 0.60, 0.035)(u, v),
                             capsule(0.58, 0.60, 0.66, 0.52, 0.035)(u, v),
                             capsule(0.66, 0.52, 0.76, 0.52, 0.035)(u, v)), BLANC)


def icone_cartes(t):
    t.polygone([(0.06, 0.20), (0.38, 0.12), (0.38, 0.88), (0.06, 0.80)], (168, 230, 160))
    t.polygone([(0.38, 0.12), (0.64, 0.20), (0.64, 0.80), (0.38, 0.88)], (250, 240, 190))
    t.polygone([(0.64, 0.20), (0.94, 0.12), (0.94, 0.80), (0.64, 0.88)], (170, 215, 250))
    t.forme((0.06, 0.44, 0.94, 0.62), capsule(0.08, 0.58, 0.92, 0.46, 0.055), BLANC)
    t.forme((0.06, 0.44, 0.94, 0.62), capsule(0.08, 0.58, 0.92, 0.46, 0.022), (255, 204, 0))
    t.forme(boite_autour(0.62, 0.36, 0.16), cercle(0.62, 0.34, 0.115), (255, 59, 48))
    t.polygone([(0.545, 0.40), (0.695, 0.40), (0.62, 0.60)], (255, 59, 48))
    t.forme(boite_autour(0.62, 0.34, 0.06), cercle(0.62, 0.34, 0.05), BLANC)


def icone_fichiers(t):
    t.forme((0.10, 0.22, 0.90, 0.82), rrect(0.5, 0.52, 0.76, 0.56, 0.07), (90, 170, 255), (30, 110, 240))
    t.forme((0.10, 0.16, 0.56, 0.40), rrect(0.32, 0.28, 0.40, 0.20, 0.06), (140, 200, 255))
    t.forme((0.10, 0.34, 0.90, 0.84), rrect(0.5, 0.60, 0.76, 0.46, 0.07), (120, 190, 255), (60, 140, 250))


def icone_rappels(t):
    for i, (c, y) in enumerate((((255, 149, 0), 0.30), ((0, 122, 255), 0.52), ((52, 199, 89), 0.74))):
        t.forme(boite_autour(0.26, y, 0.09), cercle(0.26, y, 0.07), c)
        t.forme((0.38, y - 0.04, 0.86, y + 0.04),
                capsule(0.42, y, 0.82 - i * 0.08, y, 0.045), (175, 178, 188))


SEGMENTS = {"2": "abged", "7": "abc"}  # segments allumés (a haut, b/c droite, d bas, e/g/f)


def chiffre(t, chiffre_txt, cx, cy, taille, couleur):
    seg = {
        "a": (cx - taille / 2, cy - taille, cx + taille / 2, cy - taille),
        "b": (cx + taille / 2, cy - taille, cx + taille / 2, cy),
        "c": (cx + taille / 2, cy, cx + taille / 2, cy + taille),
        "d": (cx - taille / 2, cy + taille, cx + taille / 2, cy + taille),
        "e": (cx - taille / 2, cy, cx - taille / 2, cy + taille),
        "f": (cx - taille / 2, cy - taille, cx - taille / 2, cy),
        "g": (cx - taille / 2, cy, cx + taille / 2, cy),
    }
    for s in SEGMENTS[chiffre_txt]:
        x1, y1, x2, y2 = seg[s]
        t.forme((min(x1, x2) - 0.05, min(y1, y2) - 0.05, max(x1, x2) + 0.05, max(y1, y2) + 0.05),
                capsule(x1, y1, x2, y2, 0.055), couleur)


def icone_calendrier(t):
    t.forme((0, 0, 1, 0.28), rrect(0.5, 0.14, 1.02, 0.30, 0.01), (255, 59, 48), (230, 30, 40))
    chiffre(t, "2", 0.35, 0.62, 0.17, NOIR)
    chiffre(t, "7", 0.66, 0.62, 0.17, NOIR)


def icone_camera(t):
    t.forme((0.08, 0.26, 0.92, 0.78), rrect(0.5, 0.52, 0.80, 0.48, 0.10), (70, 72, 80), (40, 42, 48))
    t.forme((0.36, 0.16, 0.64, 0.34), rrect(0.5, 0.25, 0.26, 0.14, 0.05), (70, 72, 80))
    t.forme(boite_autour(0.5, 0.52, 0.24), cercle(0.5, 0.52, 0.21), (25, 25, 30))
    t.forme(boite_autour(0.5, 0.52, 0.17), anneau(0.5, 0.52, 0.145, 0.035), (150, 155, 165))
    t.forme(boite_autour(0.5, 0.52, 0.11), cercle(0.5, 0.52, 0.09), (30, 80, 160), (10, 30, 80))
    t.forme(boite_autour(0.46, 0.47, 0.05), cercle(0.46, 0.47, 0.032), (190, 225, 255))
    t.forme(boite_autour(0.80, 0.38, 0.05), cercle(0.80, 0.38, 0.032), (255, 214, 64))


def icone_mail(t):
    t.forme((0.10, 0.22, 0.90, 0.80), rrect(0.5, 0.51, 0.76, 0.54, 0.06), BLANC, (225, 238, 255))
    t.forme((0.12, 0.24, 0.88, 0.62), capsule(0.16, 0.28, 0.5, 0.56, 0.045), (140, 175, 225))
    t.forme((0.12, 0.24, 0.88, 0.62), capsule(0.84, 0.28, 0.5, 0.56, 0.045), (140, 175, 225))


def icone_installer(t):
    # colis IPA + flèche de téléchargement
    t.polygone([(0.50, 0.16), (0.82, 0.34), (0.50, 0.52), (0.18, 0.34)], (120, 230, 220))
    t.polygone([(0.18, 0.34), (0.50, 0.52), (0.50, 0.86), (0.18, 0.68)], (30, 170, 180))
    t.polygone([(0.82, 0.34), (0.50, 0.52), (0.50, 0.86), (0.82, 0.68)], (16, 120, 150))
    t.forme((0.42, 0.08, 0.58, 0.40), capsule(0.5, 0.12, 0.5, 0.30, 0.075), BLANC)
    t.polygone([(0.36, 0.28), (0.64, 0.28), (0.5, 0.46)], BLANC)


def icone_dolphy(t):
    t.forme((0.06, 0.30, 0.94, 0.80), ellipse(0.50, 0.55, 0.40, 0.20, -0.18), (120, 200, 245), (50, 130, 220))
    t.polygone([(0.14, 0.48), (0.02, 0.30), (0.06, 0.56), (0.16, 0.64)], (70, 160, 235))
    t.polygone([(0.46, 0.38), (0.58, 0.22), (0.62, 0.42)], (70, 160, 235))
    t.forme((0.16, 0.52, 0.90, 0.82), ellipse(0.52, 0.66, 0.34, 0.13, -0.15), (235, 248, 255))
    t.forme(boite_autour(0.76, 0.50, 0.05), cercle(0.76, 0.50, 0.030), NOIR)
    for i in range(3):
        t.forme(boite_autour(0.24 + i * 0.14, 0.86, 0.06),
                anneau(0.24 + i * 0.14, 0.88, 0.055, 0.022), (190, 235, 255))


def icone_neon(t):
    t.forme((0.10, 0.62, 0.90, 0.82), ellipse(0.5, 0.74, 0.38, 0.07), (255, 45, 180))
    t.polygone([(0.14, 0.66), (0.24, 0.52), (0.40, 0.40), (0.64, 0.40), (0.80, 0.54), (0.88, 0.66)], (35, 38, 60))
    t.polygone([(0.42, 0.45), (0.62, 0.45), (0.72, 0.54), (0.34, 0.54)], (90, 220, 255))
    for cx in (0.30, 0.72):
        t.forme(boite_autour(cx, 0.68, 0.11), cercle(cx, 0.68, 0.09), (12, 12, 18))
        t.forme(boite_autour(cx, 0.68, 0.07), anneau(cx, 0.68, 0.05, 0.025), (0, 230, 255))
    t.forme((0.10, 0.58, 0.92, 0.70), capsule(0.14, 0.64, 0.88, 0.64, 0.03), (0, 230, 255))


def icone_subway(t):
    t.polygone([(0.30, 1.0), (0.44, 0.55), (0.48, 0.55), (0.44, 1.0)], (200, 205, 215))
    t.polygone([(0.56, 1.0), (0.52, 0.55), (0.56, 0.55), (0.70, 1.0)], (200, 205, 215))
    t.forme((0.22, 0.14, 0.78, 0.62), rrect(0.5, 0.38, 0.52, 0.46, 0.09), (240, 120, 30), (210, 70, 20))
    t.forme((0.30, 0.22, 0.70, 0.42), rrect(0.5, 0.32, 0.36, 0.17, 0.05), (170, 225, 250))
    for cx in (0.36, 0.64):
        t.forme(boite_autour(cx, 0.52, 0.07), cercle(cx, 0.52, 0.05), (255, 240, 170))


ICONES = {
    "IconeNotes": ((255, 255, 255), (240, 240, 245), icone_notes),
    "IconeCalculatrice": ((58, 58, 64), (10, 10, 14), icone_calculatrice),
    "IconeHorloge": ((40, 40, 46), (8, 8, 12), icone_horloge),
    "IconeMeteo": ((30, 110, 250), (90, 190, 255), icone_meteo),
    "IconePhotos": ((255, 255, 255), (238, 240, 248), icone_photos),
    "IconeSafari": ((70, 165, 255), (20, 90, 235), icone_safari),
    "IconeMessages": ((95, 235, 120), (20, 190, 70), icone_messages),
    "IconeReglages": ((200, 203, 212), (140, 144, 155), icone_reglages),
    "IconeTelephone": ((95, 235, 120), (15, 180, 65), icone_telephone),
    "IconeDopamine": ((32, 32, 46), (8, 8, 16), icone_dopamine),
    "IconeTweaks": ((120, 60, 220), (200, 60, 200), icone_tweaks),
    "IconeMusique": ((255, 90, 120), (225, 30, 70), icone_musique),
    "IconeAppStore": ((30, 130, 255), (15, 80, 235), icone_appstore),
    "IconeSante": ((255, 255, 255), (245, 240, 242), icone_sante),
    "IconeCartes": ((220, 245, 210), (190, 230, 200), icone_cartes),
    "IconeFichiers": ((245, 250, 255), (215, 235, 255), icone_fichiers),
    "IconeRappels": ((255, 255, 255), (240, 242, 248), icone_rappels),
    "IconeCalendrier": ((255, 255, 255), (242, 242, 248), icone_calendrier),
    "IconeCamera": ((215, 218, 226), (150, 154, 166), icone_camera),
    "IconeMail": ((60, 150, 255), (25, 95, 245), icone_mail),
    "IconeInstaller": ((10, 60, 80), (6, 30, 52), icone_installer),
    "IconeDolphy": ((40, 160, 240), (10, 70, 180), icone_dolphy),
    "IconeNeon": ((30, 10, 60), (8, 4, 26), icone_neon),
    "IconeSubway": ((70, 180, 90), (30, 110, 60), icone_subway),
}


def rendre(nom):
    haut, bas, dessin = ICONES[nom]
    toile = Toile(haut, bas)
    dessin(toile)
    return toile


def ecrire_png(chemin, lignes, largeur, hauteur):
    brut = b"".join(b"\x00" + bytes(ligne) for ligne in lignes)

    def bloc(type_bloc, donnees):
        crc = zlib.crc32(type_bloc + donnees) & 0xFFFFFFFF
        return struct.pack(">I", len(donnees)) + type_bloc + donnees + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", largeur, hauteur, 8, 2, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + bloc(b"IHDR", ihdr)
           + bloc(b"IDAT", zlib.compress(brut, 9)) + bloc(b"IEND", b""))
    dossier = os.path.dirname(chemin)
    if dossier:
        os.makedirs(dossier, exist_ok=True)
    with open(chemin, "wb") as f:
        f.write(png)
    return len(png)


def generer_assets(racine):
    assets = os.path.join(racine, "Assets.xcassets")
    for nom in ICONES:
        toile = rendre(nom)
        dossier = os.path.join(assets, nom + ".imageset")
        ecrire_png(os.path.join(dossier, nom + ".png"), toile.px, S, S)
        contenu = {
            "images": [{"filename": nom + ".png", "idiom": "universal", "scale": "1x"}],
            "info": {"author": "xcode", "version": 1},
        }
        with open(os.path.join(dossier, "Contents.json"), "w") as f:
            json.dump(contenu, f, indent=2)
    print(f"{len(ICONES)} icônes RobyOS générées dans {assets}")


def planche_contact(chemin):
    noms = list(ICONES)
    colonnes = 6
    lignes = (len(noms) + colonnes - 1) // colonnes
    marge, pas = 24, S // 2 + 24
    largeur = marge * 2 + colonnes * pas - 24
    hauteur = marge * 2 + lignes * pas - 24
    fond = [bytearray(bytes((24, 24, 34)) * largeur) for _ in range(hauteur)]
    for idx, nom in enumerate(noms):
        toile = rendre(nom)
        ox = marge + (idx % colonnes) * pas
        oy = marge + (idx // colonnes) * pas
        for y in range(S // 2):
            src = toile.px[y * 2]
            dst = fond[oy + y]
            for x in range(S // 2):
                # coins arrondis façon iOS
                r = 40
                cx = min(x, S // 2 - 1 - x)
                cy = min(y, S // 2 - 1 - y)
                if cx < r and cy < r and math.hypot(r - cx, r - cy) > r:
                    continue
                dst[(ox + x) * 3:(ox + x) * 3 + 3] = src[x * 6:x * 6 + 3]
    ecrire_png(chemin, fond, largeur, hauteur)
    print(f"Planche contact : {chemin}")


if __name__ == "__main__":
    racine = os.path.dirname(os.path.abspath(__file__))
    if "--contact" in sys.argv:
        planche_contact(sys.argv[sys.argv.index("--contact") + 1])
    else:
        generer_assets(racine)
