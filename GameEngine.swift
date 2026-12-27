import SwiftUI

enum EtatJeu {
    case menu, enJeu, pause, gameOver
}

enum TypeObstacle {
    case barriere   // basse : on saute par-dessus
    case train      // haut : on change de voie (ou jetpack)
    case panneau    // en hauteur : on glisse dessous
}

struct Obstacle: Identifiable {
    let id = UUID()
    var voie: Double
    var z: Double          // distance devant le joueur, 100 = loin, 0 = sur lui
    var type: TypeObstacle
    var touche = false
    var teinte: Int        // variante de couleur du train
}

struct Piece: Identifiable {
    let id = UUID()
    var voie: Double
    var z: Double
    var hauteur: Double    // 0 = au sol, plus haut = en l'air
}

final class GameEngine: ObservableObject {
    @Published var tick = 0
    @Published var etat: EtatJeu = .menu

    // Joueur
    var voieCible = 0          // -1, 0, 1
    var voieX: Double = 0      // position laterale lissee
    var hauteurSaut: Double = 0
    var vitesseVerticale: Double = 0
    var auSol = true
    var glissadeRestante: Double = 0
    var invulnerableRestant: Double = 0
    var coeurs = 2
    var gardeProximite: Double = 1   // 1 = juste derriere, 0 = loin
    var tempsJeu: Double = 0

    // Partie
    var score: Double = 0
    var distance: Double = 0
    var piecesRamassees = 0
    var vitesseActuelle: Double = 18
    var meilleurScore = UserDefaults.standard.integer(forKey: "robySurfMeilleurScore")
    var nouveauRecord = false

    var obstacles: [Obstacle] = []
    var pieces: [Piece] = []

    private var timerObstacle: Double = 1.2
    private var timerPieces: Double = 0.4
    private var timerPluie: Double = 0
    private var timerBouclier: Double = 0
    private var timerAutopilote: Double = 0

    func demarrer(mods: Mods) {
        voieCible = 0; voieX = 0
        hauteurSaut = 0; vitesseVerticale = 0; auSol = true
        glissadeRestante = 0; invulnerableRestant = 0
        coeurs = mods.bouclier ? 5 : 2
        gardeProximite = 1
        tempsJeu = 0; score = 0; distance = 0; piecesRamassees = 0
        vitesseActuelle = 18; nouveauRecord = false
        obstacles = []; pieces = []
        timerObstacle = 1.4; timerPieces = 0.3; timerPluie = 0
        timerBouclier = 0; timerAutopilote = 0
        etat = .enJeu
        tick += 1
    }

    func retourMenu() {
        etat = .menu
        tick += 1
    }

    // MARK: - Controles

    func bouger(direction: Int, mods: Mods) {
        guard etat == .enJeu else { return }
        let d = mods.commandesInversees ? -direction : direction
        voieCible = max(-1, min(1, voieCible + d))
    }

    func sauter(mods: Mods) {
        guard etat == .enJeu else { return }
        if mods.jetpack { return }
        if auSol || mods.sautsInfinis {
            let facteurGravite = mods.graviteFaible ? 0.8 : 1.0
            vitesseVerticale = 640 * mods.hauteurSaut * facteurGravite
            auSol = false
            glissadeRestante = 0
        }
    }

    func glisser(mods: Mods) {
        guard etat == .enJeu else { return }
        if !auSol && !mods.jetpack {
            vitesseVerticale = min(vitesseVerticale, -900) // chute rapide
        }
        glissadeRestante = mods.superGlissade ? 1.4 : 0.7
    }

    var glisse: Bool { glissadeRestante > 0 }

    // MARK: - Boucle de jeu

    func update(dt: Double, mods: Mods) {
        guard etat == .enJeu else { return }
        tempsJeu += dt

        // Vitesse
        var v = min(34.0, 18.0 + distance * 0.004)
        if mods.turbo { v *= 1.5 }
        if mods.ralenti { v *= 0.55 }
        if glisse && mods.superGlissade { v *= 1.35 }
        v *= mods.vitesse
        vitesseActuelle = v
        distance += v * dt
        score += v * dt * Double(mods.multiplicateurScore)

        // Deplacement lateral lisse
        let ecart = Double(voieCible) - voieX
        voieX += ecart * min(1.0, dt * 10.0)

        // Saut / jetpack
        if mods.jetpack {
            hauteurSaut += (195.0 - hauteurSaut) * min(1.0, dt * 3.0)
            vitesseVerticale = 0
            auSol = false
        } else if !auSol {
            hauteurSaut += vitesseVerticale * dt
            let g = 1550.0 * mods.gravite * (mods.graviteFaible ? 0.42 : 1.0)
            vitesseVerticale -= g * dt
            if hauteurSaut <= 0 {
                hauteurSaut = 0
                vitesseVerticale = 0
                auSol = true
            }
        }

        if glissadeRestante > 0 { glissadeRestante -= dt }
        if invulnerableRestant > 0 { invulnerableRestant -= dt }
        gardeProximite = max(0.22, gardeProximite - dt * 0.18)

        // Bouclier : regeneration d'un coeur toutes les 8 secondes, max 5
        if mods.bouclier && coeurs < 5 {
            timerBouclier += dt
            if timerBouclier >= 8 {
                timerBouclier = 0
                coeurs += 1
            }
        }

        if mods.autopilote { autopilote(dt: dt, mods: mods) }

        generer(dt: dt, mods: mods)
        avancerEntites(dt: dt, mods: mods)
        collisions(mods: mods)

        tick += 1
    }

    private func autopilote(dt: Double, mods: Mods) {
        timerAutopilote -= dt
        guard timerAutopilote <= 0 else { return }
        timerAutopilote = 0.12
        // Obstacle le plus proche sur notre voie
        let danger = obstacles
            .filter { $0.z > 0 && $0.z < 30 && abs($0.voie - Double(voieCible)) < 0.6 }
            .sorted { $0.z < $1.z }
            .first
        guard let d = danger else { return }
        switch d.type {
        case .barriere:
            if d.z < 13 { sauter(mods: mods) }
        case .panneau:
            if d.z < 13 { glisser(mods: mods) }
        case .train:
            if mods.jetpack { return }
            let voiesLibres = [-1, 0, 1].filter { voie in
                !obstacles.contains {
                    $0.z > 0 && $0.z < 34 && abs($0.voie - Double(voie)) < 0.6 && $0.type == .train
                }
            }
            if let libre = voiesLibres.min(by: { abs($0 - voieCible) < abs($1 - voieCible) }) {
                voieCible = libre
            }
        }
    }

    private func generer(dt: Double, mods: Mods) {
        if mods.aucunObstacle {
            obstacles.removeAll()
        } else {
            timerObstacle -= dt
            if timerObstacle <= 0 {
                let base = 1.25 / mods.densiteObstacles
                timerObstacle = max(0.45, base * Double.random(in: 0.8...1.25) * (20.0 / max(12.0, vitesseActuelle)))
                genererObstacles()
            }
        }

        timerPieces -= dt
        if timerPieces <= 0 {
            timerPieces = max(0.35, 1.1 / mods.quantitePieces) * Double.random(in: 0.7...1.2)
            let voie = Double(Int.random(in: -1...1))
            let nombre = max(3, Int((5.0 * mods.quantitePieces).rounded()))
            let enAir = Bool.random() && Bool.random()
            for i in 0..<nombre {
                pieces.append(Piece(voie: voie, z: 100 + Double(i) * 4,
                                    hauteur: enAir ? 90 : 0))
            }
        }

        if mods.pluieDePieces {
            timerPluie -= dt
            if timerPluie <= 0 {
                timerPluie = 0.16
                pieces.append(Piece(voie: Double.random(in: -1.2...1.2),
                                    z: Double.random(in: 70...105),
                                    hauteur: Double.random(in: 0...130)))
            }
        }
    }

    private func genererObstacles() {
        let voies = [-1, 0, 1].shuffled()
        // Toujours laisser au moins une voie libre de train
        let nbBloquees = Bool.random() ? 1 : 2
        for i in 0..<nbBloquees {
            let tirage = Double.random(in: 0...1)
            let type: TypeObstacle = tirage < 0.42 ? .train : (tirage < 0.75 ? .barriere : .panneau)
            obstacles.append(Obstacle(voie: Double(voies[i]), z: 100,
                                      type: type, teinte: Int.random(in: 0...2)))
        }
    }

    private func avancerEntites(dt: Double, mods: Mods) {
        let pas = vitesseActuelle * dt
        for i in obstacles.indices { obstacles[i].z -= pas }
        obstacles.removeAll { $0.z < -8 }

        for i in pieces.indices {
            pieces[i].z -= pas
            if mods.aimantGeant && pieces[i].z < 38 && pieces[i].z > -2 {
                // La piece est attiree vers le joueur
                pieces[i].voie += (voieX - pieces[i].voie) * min(1.0, dt * 6.0)
                pieces[i].hauteur += (hauteurSaut - pieces[i].hauteur) * min(1.0, dt * 6.0)
            }
        }
        pieces.removeAll { $0.z < -6 }
    }

    private func collisions(mods: Mods) {
        // Pieces
        var restantes: [Piece] = []
        restantes.reserveCapacity(pieces.count)
        let rayon = mods.aimantGeant ? 1.7 : 0.62
        for p in pieces {
            let proche = p.z > -2.5 && p.z < 3.0 && abs(p.voie - voieX) < rayon
            let bonneHauteur = mods.aimantGeant || abs(p.hauteur - hauteurSaut) < 95
            if proche && bonneHauteur {
                piecesRamassees += mods.valeurPiece
                score += Double(10 * mods.valeurPiece * mods.multiplicateurScore)
            } else {
                restantes.append(p)
            }
        }
        pieces = restantes

        // Obstacles
        var obstaclesRestants: [Obstacle] = []
        for var o in obstacles {
            var supprime = false
            let surNous = o.z > -1.5 && o.z < 2.5 && abs(o.voie - voieX) < 0.55
            if surNous && !o.touche {
                let heurte: Bool
                switch o.type {
                case .barriere: heurte = hauteurSaut < 58
                case .train: heurte = hauteurSaut < 175
                case .panneau: heurte = !glisse
                }
                if heurte {
                    o.touche = true
                    if mods.invincible {
                        supprime = true
                        score += Double(50 * mods.multiplicateurScore)
                    } else if invulnerableRestant <= 0 {
                        coeurs -= 1
                        gardeProximite = 1
                        invulnerableRestant = 1.6
                        if coeurs <= 0 {
                            terminer()
                        }
                    }
                }
            }
            if !supprime { obstaclesRestants.append(o) }
        }
        obstacles = obstaclesRestants
    }

    private func terminer() {
        etat = .gameOver
        let final = Int(score)
        if final > meilleurScore {
            meilleurScore = final
            nouveauRecord = true
            UserDefaults.standard.set(final, forKey: "robySurfMeilleurScore")
        }
    }
}
