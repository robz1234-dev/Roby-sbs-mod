import SwiftUI

/// Tous les mods de Roby Surf Mod. Chaque reglage a un effet reel en partie :
/// gameplay dans GameEngine, visuel dans Drawing.
final class Mods: ObservableObject {
    // Joueur
    @Published var invincible = false
    @Published var bouclier = false        // 5 coeurs + regeneration
    @Published var aimantGeant = false
    @Published var jetpack = false
    @Published var sautsInfinis = false
    @Published var graviteFaible = false
    @Published var superGlissade = false
    @Published var autopilote = false
    @Published var pasDeGarde = false
    @Published var commandesInversees = false

    // Score et pieces
    @Published var scoreX10 = false
    @Published var scoreX100 = false
    @Published var pluieDePieces = false
    @Published var piecesDoubles = false
    @Published var piecesGeantes = false

    // Monde
    @Published var aucunObstacle = false
    @Published var turbo = false
    @Published var ralenti = false
    @Published var neige = false
    @Published var nuit = false
    @Published var trainsDores = false

    // Visuel
    @Published var geant = false
    @Published var mini = false
    @Published var neon = false
    @Published var arcEnCiel = false

    // Sliders
    @Published var vitesse: Double = 1.0        // 0.5 ... 2.0
    @Published var hauteurSaut: Double = 1.0    // 0.6 ... 1.8
    @Published var camera: Double = 0.5         // 0 ... 1
    @Published var taillePerso: Double = 1.0    // 0.6 ... 1.6
    @Published var quantitePieces: Double = 1.0 // 0.5 ... 3.0
    @Published var densiteObstacles: Double = 1.0 // 0.3 ... 2.0
    @Published var gravite: Double = 1.0        // 0.4 ... 1.6

    var multiplicateurScore: Int {
        if scoreX100 { return 100 }
        if scoreX10 { return 10 }
        return 1
    }

    var valeurPiece: Int {
        var v = 1
        if piecesDoubles { v *= 2 }
        if piecesGeantes { v *= 5 }
        return v
    }

    var echellePerso: Double {
        var e = taillePerso
        if geant { e *= 1.7 }
        if mini { e *= 0.55 }
        return e
    }

    var nombreActifs: Int {
        let toggles = [invincible, bouclier, aimantGeant, jetpack, sautsInfinis,
                       graviteFaible, superGlissade, autopilote, pasDeGarde,
                       commandesInversees, scoreX10, scoreX100, pluieDePieces,
                       piecesDoubles, piecesGeantes, aucunObstacle, turbo,
                       ralenti, neige, nuit, trainsDores, geant, mini, neon,
                       arcEnCiel]
        return toggles.filter { $0 }.count
    }

    func toutDesactiver() {
        invincible = false; bouclier = false; aimantGeant = false
        jetpack = false; sautsInfinis = false; graviteFaible = false
        superGlissade = false; autopilote = false; pasDeGarde = false
        commandesInversees = false; scoreX10 = false; scoreX100 = false
        pluieDePieces = false; piecesDoubles = false; piecesGeantes = false
        aucunObstacle = false; turbo = false; ralenti = false
        neige = false; nuit = false; trainsDores = false
        geant = false; mini = false; neon = false; arcEnCiel = false
        vitesse = 1.0; hauteurSaut = 1.0; camera = 0.5; taillePerso = 1.0
        quantitePieces = 1.0; densiteObstacles = 1.0; gravite = 1.0
    }

    func presetDieu() {
        toutDesactiver()
        invincible = true; bouclier = true; aimantGeant = true
        scoreX100 = true; pluieDePieces = true; piecesGeantes = true
        pasDeGarde = true; arcEnCiel = true
        quantitePieces = 2.0
    }

    func presetChaos() {
        toutDesactiver()
        turbo = true; pluieDePieces = true; geant = true; neon = true
        sautsInfinis = true; graviteFaible = true; scoreX10 = true
        vitesse = 1.6; hauteurSaut = 1.5; densiteObstacles = 1.6
        quantitePieces = 2.5; camera = 0.8
    }

    func presetNoel() {
        toutDesactiver()
        neige = true; nuit = true; trainsDores = true; bouclier = true
        aimantGeant = true; pluieDePieces = true; arcEnCiel = true
        quantitePieces = 1.8; camera = 0.65
    }

    func presetPilote() {
        toutDesactiver()
        autopilote = true; invincible = true; aimantGeant = true
        scoreX10 = true; turbo = true; pasDeGarde = true
        vitesse = 1.3
    }
}
