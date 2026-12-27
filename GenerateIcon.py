#!/usr/bin/env python3
"""Génère l'icône Roby Surf Mod 1024x1024 (PNG, sans alpha) en Python pur.

Aucune dépendance : le PNG est écrit à la main (zlib + struct), donc le
script marche aussi bien en local que sur le runner macOS de GitHub
Actions (lancé en pre-build par XcodeGen, voir Project.yml).
Design 100 % original : ciel turquoise -> violet, voies de train en
perspective, grosse pièce dorée, casquette rouge et skate.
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
    """Ciel dégradé turquoise -> violet, sol lavande sous l'horizon."""
    horizon = 600
    if y < horizon:
        t = y / horizon
        couleur = melanger((18, 150, 210), (110, 60, 200), t)
        # Aurore verte en diagonale
        d = abs((y + x * 0.35) - 300) / 130.0
        if d < 1:
            couleur = melanger(couleur, (60, 230, 150), (1 - d) * 0.45)
        return couleur
    t = (y - horizon) / (TAILLE - horizon)
    return melanger((150, 145, 220), (215, 210, 250), t)


def dans_rail(x, y):
    """Deux rails qui convergent vers l'horizon."""
    if y < 600:
        return False
    t = (y - 600) / (TAILLE - 600)
    for centre_bas in (300, 512, 724):
        centre = 512 + (centre_bas - 512) * (0.15 + 0.85 * t)
        for decalage in (-52, 52):
            rail_x = centre + decalage * (0.15 + 0.85 * t)
            if abs(x - rail_x) <= 5 + 9 * t:
                return True
    return False


def dans_traverse(x, y):
    if y < 620:
        return False
    return (y - 620) % 78 < 16 and 150 < x < 874


def dans_piece(x, y):
    """Grosse pièce dorée en haut à droite."""
    return math.hypot(x - 760, y - 250) <= 118


def dans_piece_interieur(x, y):
    return math.hypot(x - 760, y - 250) <= 82


def dans_casquette(x, y):
    """Casquette rouge originale au centre."""
    if math.hypot(x - 470, y - 470) <= 185 and y <= 470:
        return True
    # Visière
    return 470 <= x <= 760 and 452 <= y <= 492


def dans_visage(x, y):
    return math.hypot(x - 470, y - 540) <= 150 and y > 470


def dans_skate(x, y):
    return 240 <= x <= 720 and 800 <= y <= 838


def pixel(x, y):
    if dans_piece(x, y):
        if dans_piece_interieur(x, y):
            return (255, 215, 70)
        return (245, 180, 20)
    if dans_casquette(x, y):
        return (225, 35, 35)
    if dans_visage(x, y):
        # Yeux
        if math.hypot(x - 415, y - 545) <= 17 or math.hypot(x - 525, y - 545) <= 17:
            return (25, 25, 35)
        return (250, 195, 150)
    if dans_skate(x, y):
        return (15, 180, 190)
    if dans_rail(x, y):
        return (245, 248, 255)
    if dans_traverse(x, y):
        return (110, 90, 140)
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
    dossier = os.path.dirname(chemin)
    if dossier:
        os.makedirs(dossier, exist_ok=True)
    with open(chemin, "wb") as f:
        f.write(png)
    print(f"Icône Roby Surf Mod écrite : {chemin} ({len(png)} octets)")


if __name__ == "__main__":
    racine = os.path.dirname(os.path.abspath(__file__))
    sortie = sys.argv[1] if len(sys.argv) > 1 else os.path.join(racine, "AppIcon1024.png")
    ecrire_png(sortie)
