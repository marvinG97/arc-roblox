"""Dessine l'icône (512 x 512) et la miniature (1920 x 1080) de la page Roblox.

Usage : python docs/visuels/generer.py   (nécessite Pillow)
Chaque objet est une boîte en perspective isométrique, dessinée du fond vers l'avant.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

DOSSIER = Path(__file__).parent
POLICE = "C:/Windows/Fonts/seguibl.ttf"
LISSAGE = 2  # dessin en double taille, puis réduction

BLEU, ORANGE, VERT, ROUGE = (51, 115, 217), (255, 170, 0), (51, 179, 77), (225, 60, 60)
TAPIS, GRIS, SOL = (45, 47, 54), (150, 156, 168), (112, 190, 120)


def teinte(couleur, facteur):
    return tuple(min(255, int(c * facteur)) for c in couleur)


class Scene:
    def __init__(self, largeur, hauteur, origine, unite):
        self.l, self.h = largeur * LISSAGE, hauteur * LISSAGE
        self.ox, self.oy = origine[0] * LISSAGE, origine[1] * LISSAGE
        self.u = unite * LISSAGE
        self.image = Image.new("RGB", (self.l, self.h))
        d = ImageDraw.Draw(self.image)
        haut, bas = (40, 120, 235), (165, 220, 255)
        for y in range(self.h):
            t = y / self.h
            d.line([(0, y), (self.l, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(haut, bas)))

    def p(self, x, y, z):
        return (self.ox + (x - y) * self.u * math.cos(math.pi / 6),
                self.oy + (x + y) * self.u * 0.5 - z * self.u)

    def poly(self, points, couleur, bord=None):
        d = ImageDraw.Draw(self.image)
        pts = [self.p(*q) for q in points]
        d.polygon(pts, fill=couleur)
        if bord:
            d.line(pts + [pts[0]], fill=bord, width=max(2, int(self.u * 0.05)), joint="curve")

    def ombre(self, x, y, l, p, z=0.0):
        calque = Image.new("L", self.image.size, 0)
        pts = [self.p(*q) for q in ((x, y, z), (x + l, y, z), (x + l, y + p, z), (x, y + p, z))]
        ImageDraw.Draw(calque).polygon(pts, fill=95)
        calque = calque.filter(ImageFilter.GaussianBlur(self.u * 0.18))
        self.image.paste((20, 40, 30), (0, 0), calque)

    def boite(self, x, y, z, l, p, h, couleur):
        bord = teinte(couleur, 0.5)
        X, Y, Z = x + l, y + p, z + h
        self.poly([(x, Y, z), (X, Y, z), (X, Y, Z), (x, Y, Z)], teinte(couleur, 0.86), bord)
        self.poly([(X, y, z), (X, Y, z), (X, Y, Z), (X, y, Z)], teinte(couleur, 0.66), bord)
        self.poly([(x, y, Z), (X, y, Z), (X, Y, Z), (x, Y, Z)], teinte(couleur, 1.14), bord)

    def sol(self, x0, x1, y0, y1):
        self.boite(x0, y0, -0.8, x1 - x0, y1 - y0, 0.8, SOL)
        d = ImageDraw.Draw(self.image)
        for i in range(x0 + 2, x1, 2):
            d.line([self.p(i, y0, 0), self.p(i, y1, 0)], fill=teinte(SOL, 1.05), width=LISSAGE)
        for j in range(y0 + 2, y1, 2):
            d.line([self.p(x0, j, 0), self.p(x1, j, 0)], fill=teinte(SOL, 1.05), width=LISSAGE)

    def signe(self, x, y, z, texte, taille, couleur=(255, 255, 255)):
        """Texte posé sur une face avant (côté y), incliné comme elle."""
        police = ImageFont.truetype(POLICE, 200)
        g, h, dr, b = police.getbbox(texte)
        calque = Image.new("RGBA", (dr - g + 20, b - h + 20), (0, 0, 0, 0))
        ImageDraw.Draw(calque).text((10 - g, 10 - h), texte, font=police, fill=couleur)
        e = taille * self.u / calque.height
        cx, sy = e * math.cos(math.pi / 6), e * 0.5
        w, ht = calque.size
        lw, lh = int(w * cx), int(w * sy + ht * e)
        # Transformation inverse : pixel d'arrivée -> pixel du texte.
        incline = calque.transform((lw, lh), Image.AFFINE,
                                   (1 / cx, 0, 0, -sy / (cx * e), 1 / e, 0), Image.BICUBIC)
        px, py = self.p(x, y, z)
        self.image.paste(incline, (int(px - lw / 2), int(py - lh / 2)), incline)

    def titre(self, texte, centre, taille, couleur=(255, 255, 255)):
        police = ImageFont.truetype(POLICE, taille * LISSAGE)
        ImageDraw.Draw(self.image).text(
            (centre[0] * LISSAGE, centre[1] * LISSAGE), texte, font=police, fill=couleur,
            anchor="mm", stroke_width=int(taille * 0.09) * LISSAGE, stroke_fill=(22, 34, 66))

    def enregistrer(self, nom):
        self.image.resize((self.l // LISSAGE, self.h // LISSAGE), Image.LANCZOS).save(DOSSIER / nom)


def personnage(s, x, y, z):
    s.ombre(x - 0.1, y - 0.1, 1.5, 2.2, z)
    s.boite(x, y, z, 0.8, 0.85, 1.6, (52, 60, 84))
    s.boite(x, y + 0.9, z, 0.8, 0.85, 1.6, (52, 60, 84))
    s.boite(x, y - 0.7, z + 1.6, 0.8, 0.65, 1.7, (245, 205, 160))
    s.boite(x, y, z + 1.6, 0.8, 1.75, 1.7, (70, 140, 240))
    s.boite(x, y + 1.8, z + 1.6, 0.8, 0.65, 1.7, (245, 205, 160))
    s.boite(x - 0.1, y + 0.35, z + 3.35, 1.0, 1.05, 1.05, (245, 205, 160))
    s.boite(x - 0.15, y + 0.3, z + 4.3, 1.1, 1.15, 0.35, ROUGE)


def machine(s, longueur, blocs):
    """Distributeur au fond, tapis, blocs, puis collecteur devant."""
    s.ombre(0, 0, longueur, 4.6)
    s.boite(0, 0, 0, longueur, 0.5, 1.5, GRIS)
    s.boite(0, 0.5, 0, longueur, 3.2, 0.9, TAPIS)
    for i in range(1, int(longueur), 2):  # chevrons : sens du tapis
        s.poly([(i, 0.8, 0.91), (i + 0.35, 0.8, 0.91), (i + 1.05, 2.1, 0.91), (i + 0.35, 3.4, 0.91),
                (i, 3.4, 0.91), (i + 0.7, 2.1, 0.91)], (92, 96, 110))
    for x in blocs:
        s.ombre(x - 0.05, 1.0, 2.1, 2.1, 0.92)
        s.boite(x, 1.1, 0.9, 2, 2, 2, ORANGE)
        s.signe(x + 1, 3.1, 1.9, "$", 1.25)
    s.boite(0, 3.7, 0, longueur, 0.5, 1.5, GRIS)
    s.boite(longueur, -0.6, 0, 1.8, 5.4, 3.6, VERT)
    s.signe(longueur + 0.9, 4.8, 1.8, "$", 1.9)


def distributeur(s):
    s.boite(0.4, 1.1, 2.9, 2, 2, 2, ORANGE)
    s.signe(1.4, 3.1, 3.9, "$", 1.25)
    s.boite(-0.6, 0.1, 6.0, 4, 4, 2.2, BLEU)


def icone_scene():
    s = Scene(512, 512, (206, 226), 22)
    s.sol(-6, 20, -6, 16)
    machine(s, 10, (3.6, 6.8))
    distributeur(s)
    s.ombre(3.0, 7.6, 5, 4.4)
    s.boite(3.0, 7.4, 0, 5, 4.4, 0.6, ROUGE)
    personnage(s, 5.0, 8.7, 0.6)
    s.enregistrer("icone-a.png")


def icone_bloc():
    s = Scene(512, 512, (256, 250), 42)
    d = ImageDraw.Draw(s.image)
    centre = (256 * LISSAGE, 250 * LISSAGE)
    for k in range(16):  # rayons
        a, b = k * math.pi / 8, (k + 0.5) * math.pi / 8
        d.polygon([centre] + [(centre[0] + 900 * LISSAGE * math.cos(t), centre[1] + 900 * LISSAGE * math.sin(t))
                              for t in (a, b)], fill=(88, 165, 245))
    s.boite(-3.6, -1.9, -2.5, 7.2, 0.4, 0.9, GRIS)
    s.boite(-3.6, -1.5, -2.5, 7.2, 3.2, 0.5, TAPIS)
    s.ombre(-1.6, -1.6, 3.3, 3.3, -2.0)
    s.boite(-1.6, -1.6, -2.0, 3.2, 3.2, 3.2, ORANGE)
    s.signe(0, 1.6, -0.4, "$", 2.2)
    s.boite(-3.6, 1.7, -2.5, 7.2, 0.4, 0.9, GRIS)
    s.enregistrer("icone-b.png")


def miniature():
    s = Scene(1920, 1080, (820, 460), 47)
    s.sol(-7, 22, -7, 14)
    machine(s, 14, (3.4, 6.8, 10.2))
    distributeur(s)
    s.ombre(4.0, 7.7, 5, 4.4)
    s.boite(4.0, 7.5, 0, 5, 4.4, 0.6, ROUGE)
    personnage(s, 6.0, 8.8, 0.6)
    s.titre("CONSTRUIS", (1445, 150), 112)
    s.titre("TON TYCOON !", (1445, 285), 112, (255, 205, 60))
    s.enregistrer("miniature.png")


icone_scene()
icone_bloc()
miniature()
