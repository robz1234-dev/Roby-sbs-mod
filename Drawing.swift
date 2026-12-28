import SwiftUI

// Dessin 100 % original en Canvas : aucun asset externe.
// Perspective simple : z = 100 (loin) -> 0 (sur le joueur).

private func projection(voie: Double, z: Double, taille: CGSize, camera: Double)
    -> (point: CGPoint, t: Double, largeurVoie: Double) {
    let horizon = taille.height * (0.40 - 0.15 * camera)
    let bas = taille.height * 0.96
    let t = max(0.0, min(1.0, 1.0 - z / 108.0))
    let y = horizon + (bas - horizon) * pow(t, 2.15)
    let largeurVoie = Double(taille.width) * 0.31 * (0.16 + 0.84 * t)
    let x = Double(taille.width) / 2 + voie * largeurVoie
    return (CGPoint(x: x, y: y), t, largeurVoie)
}

private func rect(_ ctx: GraphicsContext, _ r: CGRect, _ couleur: Color, rayon: Double = 0) {
    ctx.fill(Path(roundedRect: r, cornerRadius: rayon), with: .color(couleur))
}

private func ellipse(_ ctx: GraphicsContext, centre: CGPoint, rx: Double, ry: Double, couleur: Color) {
    let r = CGRect(x: centre.x - rx, y: centre.y - ry, width: rx * 2, height: ry * 2)
    ctx.fill(Path(ellipseIn: r), with: .color(couleur))
}

private func ligne(_ ctx: GraphicsContext, de a: CGPoint, a b: CGPoint,
                   couleur: Color, epaisseur: Double) {
    var p = Path()
    p.move(to: a)
    p.addLine(to: b)
    ctx.stroke(p, with: .color(couleur),
               style: StrokeStyle(lineWidth: epaisseur, lineCap: .round))
}

private func triangle(_ ctx: GraphicsContext, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint, couleur: Color) {
    var p = Path()
    p.move(to: a); p.addLine(to: b); p.addLine(to: c); p.closeSubpath()
    ctx.fill(p, with: .color(couleur))
}

func dessinerScene(ctx: GraphicsContext, taille: CGSize, moteur: GameEngine, mods: Mods) {
    let w = Double(taille.width)
    let h = Double(taille.height)
    let temps = moteur.tempsJeu
    let horizon = h * (0.40 - 0.15 * mods.camera)

    // Ciel
    let ciel: [Color] = mods.nuit
        ? [Color(red: 0.05, green: 0.07, blue: 0.25),
           Color(red: 0.16, green: 0.10, blue: 0.38),
           Color(red: 0.35, green: 0.20, blue: 0.45)]
        : [Color(red: 0.15, green: 0.55, blue: 0.85),
           Color(red: 0.35, green: 0.75, blue: 0.95),
           Color(red: 0.85, green: 0.90, blue: 1.0)]
    ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)),
             with: .linearGradient(Gradient(colors: ciel),
                                   startPoint: CGPoint(x: 0, y: 0),
                                   endPoint: CGPoint(x: 0, y: horizon + 40)))

    // Etoiles la nuit
    if mods.nuit {
        for i in 0..<70 {
            let x = Double((i * 137) % 997) / 997.0 * w
            let y = Double((i * 89) % 613) / 613.0 * horizon * 0.95
            let r = 1.0 + Double(i % 3) * 0.7
            ellipse(ctx, centre: CGPoint(x: x, y: y), rx: r, ry: r,
                    couleur: .white.opacity(0.85))
        }
        ellipse(ctx, centre: CGPoint(x: w * 0.82, y: h * 0.09), rx: 26, ry: 26,
                couleur: Color(red: 0.98, green: 0.95, blue: 0.80))
    }

    // Aurore boreale (ambiance Pole Nord originale)
    for bande in 0..<3 {
        var p = Path()
        let baseY = h * (0.10 + Double(bande) * 0.045)
        p.move(to: CGPoint(x: -20, y: baseY))
        for pas in 0...12 {
            let x = w * Double(pas) / 12.0
            let y = baseY + sin(Double(pas) * 0.9 + temps * 0.7 + Double(bande)) * 14
            p.addLine(to: CGPoint(x: x, y: y))
        }
        let couleurs: [Color] = [.green, .cyan, .purple]
        ctx.stroke(p, with: .color(couleurs[bande].opacity(mods.nuit ? 0.40 : 0.22)),
                   style: StrokeStyle(lineWidth: 16, lineCap: .round))
    }

    // Montagnes et village au loin
    for i in 0..<7 {
        let x = w * (Double(i) / 6.0) - 30
        let hauteurMont = 55.0 + Double((i * 41) % 50)
        triangle(ctx, CGPoint(x: x - 70, y: horizon + 6),
                 CGPoint(x: x + 10, y: horizon - hauteurMont),
                 CGPoint(x: x + 90, y: horizon + 6),
                 couleur: mods.nuit ? Color(red: 0.20, green: 0.22, blue: 0.42)
                                    : Color(red: 0.55, green: 0.68, blue: 0.88))
        triangle(ctx, CGPoint(x: x - 14, y: horizon - hauteurMont + 26),
                 CGPoint(x: x + 10, y: horizon - hauteurMont),
                 CGPoint(x: x + 34, y: horizon - hauteurMont + 26),
                 couleur: .white.opacity(0.9))
    }

    // Sol enneige
    var sol = Path()
    sol.move(to: CGPoint(x: 0, y: horizon))
    sol.addLine(to: CGPoint(x: w, y: horizon))
    sol.addLine(to: CGPoint(x: w, y: h))
    sol.addLine(to: CGPoint(x: 0, y: h))
    sol.closeSubpath()
    ctx.fill(sol, with: .linearGradient(
        Gradient(colors: mods.nuit
            ? [Color(red: 0.45, green: 0.42, blue: 0.68), Color(red: 0.72, green: 0.68, blue: 0.92)]
            : [Color(red: 0.78, green: 0.80, blue: 0.98), Color(red: 0.95, green: 0.95, blue: 1.0)]),
        startPoint: CGPoint(x: 0, y: horizon), endPoint: CGPoint(x: 0, y: h)))

    // Plateforme des voies
    let hautGauche = projection(voie: -1.85, z: 108, taille: taille, camera: mods.camera).point
    let hautDroite = projection(voie: 1.85, z: 108, taille: taille, camera: mods.camera).point
    let basGauche = projection(voie: -1.85, z: 0, taille: taille, camera: mods.camera).point
    let basDroite = projection(voie: 1.85, z: 0, taille: taille, camera: mods.camera).point
    var plateforme = Path()
    plateforme.move(to: hautGauche); plateforme.addLine(to: hautDroite)
    plateforme.addLine(to: CGPoint(x: basDroite.x, y: h))
    plateforme.addLine(to: CGPoint(x: basGauche.x, y: h))
    plateforme.closeSubpath()
    ctx.fill(plateforme, with: .color(mods.neon
        ? Color(red: 0.10, green: 0.05, blue: 0.25)
        : Color(red: 0.62, green: 0.58, blue: 0.85)))

    // Traverses qui defilent
    let phase = moteur.distance.truncatingRemainder(dividingBy: 6.0)
    for k in 0..<18 {
        let z = Double(k) * 6.0 - phase
        if z < 0 { continue }
        let g = projection(voie: -1.7, z: z, taille: taille, camera: mods.camera)
        let d = projection(voie: 1.7, z: z, taille: taille, camera: mods.camera)
        ligne(ctx, de: g.point, a: d.point,
              couleur: mods.neon ? .cyan.opacity(0.55) : Color(red: 0.45, green: 0.36, blue: 0.55).opacity(0.8),
              epaisseur: 1.5 + g.t * 7)
    }

    // Rails des 3 voies
    for voie in [-1.0, 0.0, 1.0] {
        for decalage in [-0.30, 0.30] {
            let haut = projection(voie: voie + decalage * 0.4, z: 108, taille: taille, camera: mods.camera).point
            let bas = projection(voie: voie + decalage, z: 0, taille: taille, camera: mods.camera).point
            ligne(ctx, de: haut, a: CGPoint(x: bas.x, y: h),
                  couleur: mods.neon ? Color(red: 1.0, green: 0.0, blue: 1.0) : Color(red: 0.92, green: 0.94, blue: 1.0),
                  epaisseur: mods.neon ? 3.5 : 3)
        }
    }

    // Sapins sur les cotes
    let phaseSapin = moteur.distance.truncatingRemainder(dividingBy: 15.0)
    for k in 0..<8 {
        let z = Double(k) * 15.0 - phaseSapin + 4
        if z < 1 { continue }
        for cote in [-2.35, 2.35] {
            let pr = projection(voie: cote, z: z, taille: taille, camera: mods.camera)
            let s = 14.0 + pr.t * 95.0
            triangle(ctx, CGPoint(x: pr.point.x - s * 0.42, y: pr.point.y),
                     CGPoint(x: pr.point.x, y: pr.point.y - s),
                     CGPoint(x: pr.point.x + s * 0.42, y: pr.point.y),
                     couleur: mods.nuit ? Color(red: 0.08, green: 0.30, blue: 0.28)
                                        : Color(red: 0.10, green: 0.48, blue: 0.38))
            ellipse(ctx, centre: CGPoint(x: pr.point.x, y: pr.point.y - s * 0.92),
                    rx: s * 0.10, ry: s * 0.10, couleur: .yellow)
        }
    }

    // Pieces (de la plus loin a la plus proche)
    for piece in moteur.pieces.sorted(by: { $0.z > $1.z }) {
        let pr = projection(voie: piece.voie, z: piece.z, taille: taille, camera: mods.camera)
        let rayonBase = (4.0 + pr.t * 17.0) * (mods.piecesGeantes ? 1.7 : 1.0)
        let centre = CGPoint(x: pr.point.x,
                             y: pr.point.y - piece.hauteur * (0.25 + pr.t) * (h / 850.0) - rayonBase)
        let rotation = abs(sin(temps * 5 + piece.z * 0.3))
        ellipse(ctx, centre: centre, rx: max(2.5, rayonBase * (0.35 + 0.65 * rotation)),
                ry: rayonBase, couleur: Color(red: 1.0, green: 0.78, blue: 0.15))
        ellipse(ctx, centre: centre, rx: max(1.5, rayonBase * 0.55 * (0.35 + 0.65 * rotation)),
                ry: rayonBase * 0.62, couleur: Color(red: 1.0, green: 0.90, blue: 0.40))
    }

    // Obstacles
    for obstacle in moteur.obstacles.sorted(by: { $0.z > $1.z }) {
        dessinerObstacle(ctx: ctx, taille: taille, obstacle: obstacle, mods: mods)
    }

    // Garde derriere le joueur
    if !mods.pasDeGarde && moteur.etat != .menu {
        dessinerGarde(ctx: ctx, taille: taille, moteur: moteur, mods: mods)
    }

    // Personnage
    dessinerJoueur(ctx: ctx, taille: taille, moteur: moteur, mods: mods)

    // Neige
    if mods.neige {
        for i in 0..<90 {
            let vitesse = 45.0 + Double(i % 4) * 28.0
            let x = (Double((i * 173) % 1000) / 1000.0 * w + sin(temps + Double(i)) * 12)
                .truncatingRemainder(dividingBy: w)
            let y = (Double((i * 251) % 1000) / 1000.0 * h + temps * vitesse)
                .truncatingRemainder(dividingBy: h)
            let r = 1.6 + Double(i % 3)
            ellipse(ctx, centre: CGPoint(x: x, y: y), rx: r, ry: r, couleur: .white.opacity(0.95))
        }
    }
}

private func dessinerObstacle(ctx: GraphicsContext, taille: CGSize,
                              obstacle: Obstacle, mods: Mods) {
    let pr = projection(voie: obstacle.voie, z: obstacle.z, taille: taille, camera: mods.camera)
    let largeur = pr.largeurVoie * 0.94
    let bas = pr.point.y
    let cx = pr.point.x

    switch obstacle.type {
    case .train:
        let hauteur = largeur * 1.45
        let corps: Color
        if mods.trainsDores {
            corps = Color(red: 0.98, green: 0.72, blue: 0.12)
        } else if mods.neon {
            corps = [Color.cyan, Color(red: 1.0, green: 0.0, blue: 1.0), Color.green][obstacle.teinte % 3]
        } else {
            corps = [Color(red: 0.05, green: 0.62, blue: 0.66),
                     Color(red: 0.45, green: 0.30, blue: 0.85),
                     Color(red: 0.90, green: 0.35, blue: 0.30)][obstacle.teinte % 3]
        }
        // Ombre
        ellipse(ctx, centre: CGPoint(x: cx, y: bas + 4), rx: largeur * 0.52,
                ry: largeur * 0.10, couleur: .black.opacity(0.25))
        rect(ctx, CGRect(x: cx - largeur / 2, y: bas - hauteur,
                         width: largeur, height: hauteur), corps, rayon: largeur * 0.10)
        // Toit enneige
        rect(ctx, CGRect(x: cx - largeur * 0.46, y: bas - hauteur - largeur * 0.07,
                         width: largeur * 0.92, height: largeur * 0.13),
             .white, rayon: largeur * 0.06)
        // Pare-brise
        rect(ctx, CGRect(x: cx - largeur * 0.38, y: bas - hauteur * 0.92,
                         width: largeur * 0.76, height: hauteur * 0.30),
             Color(red: 0.12, green: 0.20, blue: 0.38), rayon: largeur * 0.06)
        // Bande et phares
        rect(ctx, CGRect(x: cx - largeur / 2, y: bas - hauteur * 0.42,
                         width: largeur, height: hauteur * 0.10),
             .white.opacity(0.85))
        for cote in [-0.30, 0.30] {
            ellipse(ctx, centre: CGPoint(x: cx + cote * largeur, y: bas - hauteur * 0.20),
                    rx: largeur * 0.09, ry: largeur * 0.09, couleur: .yellow)
        }
        // Roues
        for cote in [-0.32, 0.32] {
            ellipse(ctx, centre: CGPoint(x: cx + cote * largeur, y: bas - largeur * 0.05),
                    rx: largeur * 0.11, ry: largeur * 0.11, couleur: .black.opacity(0.8))
        }

    case .barriere:
        let hauteur = largeur * 0.52
        for cote in [-0.42, 0.42] {
            rect(ctx, CGRect(x: cx + cote * largeur - largeur * 0.045,
                             y: bas - hauteur, width: largeur * 0.09, height: hauteur),
                 Color(red: 0.35, green: 0.35, blue: 0.42), rayon: 3)
        }
        rect(ctx, CGRect(x: cx - largeur / 2, y: bas - hauteur,
                         width: largeur, height: hauteur * 0.55),
             Color.orange, rayon: largeur * 0.05)
        for i in 0..<4 {
            let x = cx - largeur / 2 + largeur * (0.08 + Double(i) * 0.25)
            ligne(ctx, de: CGPoint(x: x, y: bas - hauteur + hauteur * 0.52),
                  a: CGPoint(x: x + largeur * 0.12, y: bas - hauteur + 2),
                  couleur: .white, epaisseur: max(2, largeur * 0.06))
        }

    case .panneau:
        let hauteur = largeur * 1.55
        for cote in [-0.46, 0.46] {
            rect(ctx, CGRect(x: cx + cote * largeur - largeur * 0.04,
                             y: bas - hauteur, width: largeur * 0.08, height: hauteur),
                 Color(red: 0.30, green: 0.32, blue: 0.45), rayon: 3)
        }
        rect(ctx, CGRect(x: cx - largeur / 2, y: bas - hauteur,
                         width: largeur, height: hauteur * 0.34),
             Color(red: 0.15, green: 0.45, blue: 0.90), rayon: largeur * 0.06)
        // Fleche vers le bas : il faut glisser
        let cy = bas - hauteur + hauteur * 0.17
        triangle(ctx, CGPoint(x: cx - largeur * 0.16, y: cy - hauteur * 0.09),
                 CGPoint(x: cx + largeur * 0.16, y: cy - hauteur * 0.09),
                 CGPoint(x: cx, y: cy + hauteur * 0.11), couleur: .white)
    }
}

private func dessinerJoueur(ctx: GraphicsContext, taille: CGSize,
                            moteur: GameEngine, mods: Mods) {
    let w = Double(taille.width)
    let h = Double(taille.height)
    let echelle = (h / 850.0) * mods.echellePerso
    let x = w / 2 + moteur.voieX * w * 0.31
    let solY = h * 0.90
    let y = solY - moteur.hauteurSaut * (h / 850.0)
    let temps = moteur.tempsJeu
    let course = sin(temps * 15)

    // Trainee arc-en-ciel
    if mods.arcEnCiel {
        let couleurs: [Color] = [.red, .orange, .yellow, .green, .cyan, .purple]
        for i in 0..<14 {
            let fx = x - Double(i) * 7 * echelle + sin(temps * 8 + Double(i)) * 6 * echelle
            let fy = y - 55 * echelle + Double(i % 3) * 16 * echelle
            ellipse(ctx, centre: CGPoint(x: fx, y: fy),
                    rx: (13 - Double(i) * 0.6) * echelle,
                    ry: (13 - Double(i) * 0.6) * echelle,
                    couleur: couleurs[i % couleurs.count].opacity(0.65))
        }
    }

    // Ombre au sol
    let ombreTaille = max(0.35, 1.0 - moteur.hauteurSaut / 320.0)
    ellipse(ctx, centre: CGPoint(x: x, y: solY + 8 * echelle),
            rx: 46 * echelle * ombreTaille, ry: 11 * echelle * ombreTaille,
            couleur: .black.opacity(0.28))

    var c = ctx
    if moteur.invulnerableRestant > 0 && Int(temps * 10) % 2 == 0 && !mods.invincible {
        c.opacity = 0.45
    }
    c.translateBy(x: x, y: y)
    if moteur.glisse {
        c.rotate(by: .degrees(-38))
        c.translateBy(x: 0, y: 26 * echelle)
    } else if !moteur.auSol && !mods.jetpack {
        c.rotate(by: .degrees(Double(moteur.voieCible) * 4 - 6))
    }
    let s = echelle
    let peau = Color(red: 0.98, green: 0.76, blue: 0.58)
    let hoodie = mods.neon ? Color.cyan : Color(red: 0.92, green: 0.25, blue: 0.22)
    let pantalon = Color(red: 0.16, green: 0.32, blue: 0.75)

    // Jetpack : flammes + reservoir
    if mods.jetpack {
        for cote in [-20.0, 20.0] {
            triangle(c, CGPoint(x: (cote - 11) * s, y: -62 * s),
                     CGPoint(x: (cote + 11) * s, y: -62 * s),
                     CGPoint(x: cote * s, y: (-62 + 52 + sin(temps * 30) * 12) * s),
                     couleur: .orange.opacity(0.9))
            rect(c, CGRect(x: (cote - 12) * s, y: -118 * s, width: 24 * s, height: 60 * s),
                 Color(red: 0.55, green: 0.58, blue: 0.65), rayon: 9 * s)
        }
    }

    // Jambes en course
    let jambeA = moteur.auSol ? course * 26 : 16
    let jambeB = moteur.auSol ? -course * 26 : -20
    ligne(c, de: CGPoint(x: -11 * s, y: -58 * s),
          a: CGPoint(x: (-11 + jambeA * 0.7) * s, y: -14 * s),
          couleur: pantalon, epaisseur: 17 * s)
    ligne(c, de: CGPoint(x: 11 * s, y: -58 * s),
          a: CGPoint(x: (11 + jambeB * 0.7) * s, y: -14 * s),
          couleur: pantalon, epaisseur: 17 * s)
    // Baskets
    ellipse(c, centre: CGPoint(x: (-11 + jambeA * 0.7) * s, y: -10 * s),
            rx: 15 * s, ry: 8 * s, couleur: Color(red: 0.15, green: 0.75, blue: 0.35))
    ellipse(c, centre: CGPoint(x: (11 + jambeB * 0.7) * s, y: -10 * s),
            rx: 15 * s, ry: 8 * s, couleur: Color(red: 0.15, green: 0.75, blue: 0.35))

    // Skate sous les pieds
    rect(c, CGRect(x: -42 * s, y: -6 * s, width: 84 * s, height: 9 * s),
         mods.neon ? Color(red: 1.0, green: 0.0, blue: 1.0) : Color(red: 0.10, green: 0.70, blue: 0.75), rayon: 5 * s)

    // Torse hoodie
    rect(c, CGRect(x: -27 * s, y: -122 * s, width: 54 * s, height: 68 * s),
         hoodie, rayon: 17 * s)
    rect(c, CGRect(x: -27 * s, y: -92 * s, width: 54 * s, height: 12 * s),
         .white.opacity(0.85))

    // Bras
    let brasA = moteur.auSol ? -course * 22 : -34
    let brasB = moteur.auSol ? course * 22 : 30
    ligne(c, de: CGPoint(x: -25 * s, y: -112 * s),
          a: CGPoint(x: (-40 + brasA * 0.5) * s, y: (-74 + brasA * 0.4) * s),
          couleur: hoodie, epaisseur: 14 * s)
    ligne(c, de: CGPoint(x: 25 * s, y: -112 * s),
          a: CGPoint(x: (40 + brasB * 0.5) * s, y: (-74 + brasB * 0.4) * s),
          couleur: hoodie, epaisseur: 14 * s)
    ellipse(c, centre: CGPoint(x: (-40 + brasA * 0.5) * s, y: (-72 + brasA * 0.4) * s),
            rx: 8 * s, ry: 8 * s, couleur: peau)
    ellipse(c, centre: CGPoint(x: (40 + brasB * 0.5) * s, y: (-72 + brasB * 0.4) * s),
            rx: 8 * s, ry: 8 * s, couleur: peau)

    // Capuche derriere la tete
    ellipse(c, centre: CGPoint(x: 0, y: -140 * s), rx: 30 * s, ry: 30 * s,
            couleur: Color(red: 0.96, green: 0.88, blue: 0.72))
    // Tete
    ellipse(c, centre: CGPoint(x: 0, y: -142 * s), rx: 24 * s, ry: 26 * s, couleur: peau)
    // Casquette rouge originale
    var casquette = Path()
    casquette.addArc(center: CGPoint(x: 0, y: -150 * s), radius: 25 * s,
                     startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
    casquette.closeSubpath()
    c.fill(casquette, with: .color(Color(red: 0.90, green: 0.16, blue: 0.16)))
    rect(c, CGRect(x: -8 * s, y: -156 * s, width: 46 * s, height: 9 * s),
         Color(red: 0.75, green: 0.10, blue: 0.10), rayon: 5 * s)
    // Yeux et sourire
    ellipse(c, centre: CGPoint(x: -9 * s, y: -142 * s), rx: 3.2 * s, ry: 4.2 * s, couleur: .black)
    ellipse(c, centre: CGPoint(x: 9 * s, y: -142 * s), rx: 3.2 * s, ry: 4.2 * s, couleur: .black)
    var sourire = Path()
    sourire.addArc(center: CGPoint(x: 0, y: -132 * s), radius: 9 * s,
                   startAngle: .degrees(15), endAngle: .degrees(165), clockwise: false)
    c.stroke(sourire, with: .color(.black), style: StrokeStyle(lineWidth: 2.6 * s, lineCap: .round))

    if mods.invincible {
        ellipse(c, centre: CGPoint(x: 0, y: -82 * s), rx: 62 * s, ry: 92 * s,
                couleur: Color.yellow.opacity(0.18))
    }
}

private func dessinerGarde(ctx: GraphicsContext, taille: CGSize,
                           moteur: GameEngine, mods: Mods) {
    let w = Double(taille.width)
    let h = Double(taille.height)
    let prox = moteur.gardeProximite
    let s = (h / 850.0) * (0.55 + 0.75 * prox)
    let x = w / 2 + moteur.voieX * w * 0.31 - w * 0.20 * prox - 18
    let y = h * 0.94
    let course = sin(moteur.tempsJeu * 13)
    var c = ctx
    c.translateBy(x: x, y: y)
    let uniforme = Color(red: 0.13, green: 0.28, blue: 0.62)
    let peau = Color(red: 0.92, green: 0.66, blue: 0.48)

    ligne(c, de: CGPoint(x: -13 * s, y: -62 * s),
          a: CGPoint(x: (-13 + course * 20) * s, y: -8 * s),
          couleur: uniforme, epaisseur: 19 * s)
    ligne(c, de: CGPoint(x: 13 * s, y: -62 * s),
          a: CGPoint(x: (13 - course * 20) * s, y: -8 * s),
          couleur: uniforme, epaisseur: 19 * s)
    rect(c, CGRect(x: -34 * s, y: -138 * s, width: 68 * s, height: 82 * s),
         uniforme, rayon: 18 * s)
    rect(c, CGRect(x: -34 * s, y: -104 * s, width: 68 * s, height: 11 * s),
         Color.yellow.opacity(0.9))
    ligne(c, de: CGPoint(x: -32 * s, y: -126 * s),
          a: CGPoint(x: (-52 - course * 14) * s, y: -82 * s),
          couleur: uniforme, epaisseur: 16 * s)
    ligne(c, de: CGPoint(x: 32 * s, y: -126 * s),
          a: CGPoint(x: (52 + course * 14) * s, y: -82 * s),
          couleur: uniforme, epaisseur: 16 * s)
    ellipse(c, centre: CGPoint(x: 0, y: -162 * s), rx: 27 * s, ry: 29 * s, couleur: peau)
    // Moustache + casquette de garde
    rect(c, CGRect(x: -17 * s, y: -148 * s, width: 34 * s, height: 9 * s),
         Color(red: 0.35, green: 0.22, blue: 0.12), rayon: 5 * s)
    var casquette = Path()
    casquette.addArc(center: CGPoint(x: 0, y: -172 * s), radius: 28 * s,
                     startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
    casquette.closeSubpath()
    c.fill(casquette, with: .color(uniforme))
    rect(c, CGRect(x: -30 * s, y: -178 * s, width: 60 * s, height: 9 * s),
         Color(red: 0.08, green: 0.16, blue: 0.40), rayon: 5 * s)
    ellipse(c, centre: CGPoint(x: 0, y: -190 * s), rx: 7 * s, ry: 7 * s, couleur: .yellow)

    // Petit chien creme a cote
    let dx = 58 * s
    ellipse(c, centre: CGPoint(x: dx, y: -26 * s), rx: 30 * s, ry: 19 * s,
            couleur: Color(red: 0.96, green: 0.90, blue: 0.78))
    ellipse(c, centre: CGPoint(x: dx + 30 * s, y: -42 * s), rx: 17 * s, ry: 15 * s,
            couleur: Color(red: 0.96, green: 0.90, blue: 0.78))
    ellipse(c, centre: CGPoint(x: dx + 24 * s, y: -56 * s), rx: 8 * s, ry: 13 * s,
            couleur: Color(red: 0.78, green: 0.60, blue: 0.40))
    for patte in [-18.0, 16.0] {
        ligne(c, de: CGPoint(x: dx + patte * s, y: -14 * s),
              a: CGPoint(x: dx + (patte + course * 8) * s, y: -2 * s),
              couleur: Color(red: 0.96, green: 0.90, blue: 0.78), epaisseur: 9 * s)
    }
}
