import SwiftUI

struct GameView: View {
    @StateObject private var moteur = GameEngine()
    @StateObject private var mods = Mods()
    @State private var afficherMods = false

    private let minuteur = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Canvas { ctx, taille in
                dessinerScene(ctx: ctx, taille: taille, moteur: moteur, mods: mods)
            }
            .ignoresSafeArea()
            .gesture(gesteSwipe)

            switch moteur.etat {
            case .menu:
                menuAccueil
            case .enJeu:
                hud
                controlesTactiles
            case .pause:
                hud
                ecranPause
            case .gameOver:
                ecranGameOver
            }
        }
        .statusBarHidden(true)
        .onReceive(minuteur) { _ in
            moteur.update(dt: 1.0 / 60.0, mods: mods)
        }
        .sheet(isPresented: $afficherMods) {
            ModMenuView(mods: mods)
        }
    }

    private var gesteSwipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { valeur in
                let dx = valeur.translation.width
                let dy = valeur.translation.height
                if abs(dx) > abs(dy) {
                    moteur.bouger(direction: dx > 0 ? 1 : -1, mods: mods)
                } else if dy < 0 {
                    moteur.sauter(mods: mods)
                } else {
                    moteur.glisser(mods: mods)
                }
            }
    }

    private func ouvrirMods() {
        if moteur.etat == .enJeu { moteur.etat = .pause }
        afficherMods = true
    }

    // MARK: - Menu d'accueil

    private var menuAccueil: some View {
        VStack(spacing: 18) {
            Spacer()
            Text("ROBY")
                .font(.system(size: 54, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.45), radius: 4, x: 0, y: 3)
            Text("SURF MOD")
                .font(.system(size: 54, weight: .black, design: .rounded))
                .foregroundColor(.yellow)
                .shadow(color: .black.opacity(0.45), radius: 4, x: 0, y: 3)
            Text("Notre jeu de course sur rails, version originale")
                .font(.headline)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)

            if moteur.meilleurScore > 0 {
                Label("Meilleur score : \(moteur.meilleurScore)", systemImage: "trophy.fill")
                    .font(.headline.bold())
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Color.black.opacity(0.35))
                    .foregroundColor(.yellow)
                    .clipShape(Capsule())
            }

            Button {
                moteur.demarrer(mods: mods)
            } label: {
                Label("JOUER", systemImage: "play.fill")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 52).padding(.vertical, 16)
                    .background(LinearGradient(colors: [.green, .teal],
                                               startPoint: .top, endPoint: .bottom))
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
            }

            Button {
                ouvrirMods()
            } label: {
                Label(mods.nombreActifs > 0
                        ? "MOD MENU (\(mods.nombreActifs) actifs)"
                        : "MOD MENU",
                      systemImage: "slider.horizontal.3")
                    .font(.system(size: 21, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 34).padding(.vertical, 13)
                    .background(LinearGradient(colors: [.purple, .pink],
                                               startPoint: .top, endPoint: .bottom))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
            }

            Text("Swipe : gauche / droite pour changer de voie\nHaut pour sauter, bas pour glisser")
                .font(.subheadline.bold())
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.55), radius: 3, x: 0, y: 2)
            Spacer()
        }
        .padding()
    }

    // MARK: - HUD

    private var hud: some View {
        VStack {
            HStack(alignment: .top, spacing: 10) {
                Button {
                    moteur.etat = moteur.etat == .pause ? .enJeu : .pause
                } label: {
                    Image(systemName: moteur.etat == .pause ? "play.fill" : "pause.fill")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                        .frame(width: 46, height: 46)
                        .background(Color.blue.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Int(moteur.score))")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                    Text("\(Int(moteur.distance)) m  •  x\(mods.multiplicateurScore)")
                        .font(.subheadline.bold())
                        .foregroundColor(.yellow)
                        .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Label("\(moteur.piecesRamassees)", systemImage: "circle.fill")
                        .font(.title3.bold())
                        .foregroundColor(.yellow)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.black.opacity(0.35))
                        .clipShape(Capsule())
                    Text(String(repeating: "❤️", count: max(0, moteur.coeurs)))
                        .font(.body)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)

            HStack {
                Spacer()
                Button {
                    ouvrirMods()
                } label: {
                    Label("MOD MENU", systemImage: "slider.horizontal.3")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(LinearGradient(colors: [.purple, .pink],
                                                   startPoint: .leading, endPoint: .trailing))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.4), radius: 5, x: 0, y: 3)
                }
                .padding(.trailing)
            }

            Spacer()
        }
    }

    private var controlesTactiles: some View {
        VStack {
            Spacer()
            HStack(spacing: 14) {
                boutonControle("arrow.left") { moteur.bouger(direction: -1, mods: mods) }
                boutonControle("arrow.up") { moteur.sauter(mods: mods) }
                boutonControle("arrow.down") { moteur.glisser(mods: mods) }
                boutonControle("arrow.right") { moteur.bouger(direction: 1, mods: mods) }
            }
            .padding(.bottom, 26)
        }
    }

    private func boutonControle(_ icone: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icone)
                .font(.title2.bold())
                .foregroundColor(.white)
                .frame(width: 62, height: 54)
                .background(Color.black.opacity(0.32))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: - Pause et game over

    private var ecranPause: some View {
        panneau(titre: "PAUSE") {
            boutonPanneau("Continuer", icone: "play.fill", couleurs: [.green, .teal]) {
                moteur.etat = .enJeu
            }
            boutonPanneau("MOD MENU", icone: "slider.horizontal.3", couleurs: [.purple, .pink]) {
                ouvrirMods()
            }
            boutonPanneau("Recommencer", icone: "arrow.counterclockwise", couleurs: [.orange, .red]) {
                moteur.demarrer(mods: mods)
            }
            boutonPanneau("Menu", icone: "house.fill", couleurs: [.blue, .cyan]) {
                moteur.retourMenu()
            }
        }
    }

    private var ecranGameOver: some View {
        panneau(titre: "GAME OVER") {
            if moteur.nouveauRecord {
                Label("NOUVEAU RECORD !", systemImage: "trophy.fill")
                    .font(.title3.bold())
                    .foregroundColor(.yellow)
            }
            Text("Score : \(Int(moteur.score))")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text("Distance : \(Int(moteur.distance)) m   •   Pièces : \(moteur.piecesRamassees)")
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))
            Text("Meilleur score : \(moteur.meilleurScore)")
                .font(.subheadline.bold())
                .foregroundColor(.yellow)
            boutonPanneau("Rejouer", icone: "play.fill", couleurs: [.green, .teal]) {
                moteur.demarrer(mods: mods)
            }
            boutonPanneau("MOD MENU", icone: "slider.horizontal.3", couleurs: [.purple, .pink]) {
                ouvrirMods()
            }
            boutonPanneau("Menu", icone: "house.fill", couleurs: [.blue, .cyan]) {
                moteur.retourMenu()
            }
        }
    }

    private func panneau<Contenu: View>(titre: String,
                                        @ViewBuilder contenu: () -> Contenu) -> some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 16) {
                Text(titre)
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                contenu()
            }
            .padding(28)
            .background(Color(red: 0.13, green: 0.16, blue: 0.38).opacity(0.94))
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .padding(.horizontal, 30)
        }
    }

    private func boutonPanneau(_ titre: String, icone: String, couleurs: [Color],
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(titre, systemImage: icone)
                .font(.title3.bold())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(LinearGradient(colors: couleurs,
                                           startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

// MARK: - Menu de mods

struct ModMenuView: View {
    @ObservedObject var mods: Mods
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    sectionPresets
                    sectionJoueur
                    sectionScore
                    sectionMonde
                    sectionVisuel
                    sectionSliders

                    Button(role: .destructive) {
                        mods.toutDesactiver()
                    } label: {
                        Label("Tout désactiver", systemImage: "trash")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.red.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .navigationTitle("MOD MENU (\(mods.nombreActifs))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                        .font(.headline.bold())
                }
            }
        }
    }

    private var sectionPresets: some View {
        VStack(alignment: .leading, spacing: 10) {
            titreSection("Presets")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                boutonPreset("Mode Dieu", "crown.fill", [.yellow, .orange]) { mods.presetDieu() }
                boutonPreset("Chaos Total", "tornado", [.red, .purple]) { mods.presetChaos() }
                boutonPreset("Noël Magique", "snowflake", [.cyan, .blue]) { mods.presetNoel() }
                boutonPreset("Pilote Auto+", "airplane", [.green, .teal]) { mods.presetPilote() }
            }
        }
    }

    private var sectionJoueur: some View {
        VStack(alignment: .leading, spacing: 4) {
            titreSection("Joueur")
            ligneToggle("Invincible", "shield.fill", "Tu traverses tout, +50 par obstacle", $mods.invincible)
            ligneToggle("Bouclier 5 cœurs", "heart.fill", "5 cœurs + régénération", $mods.bouclier)
            ligneToggle("Aimant géant", "magnet", "Les pièces viennent à toi", $mods.aimantGeant)
            ligneToggle("Jetpack", "flame.fill", "Tu voles au-dessus des trains", $mods.jetpack)
            ligneToggle("Sauts infinis", "arrow.up.circle.fill", "Saute même en l'air", $mods.sautsInfinis)
            ligneToggle("Gravité faible", "moon.fill", "Sauts longs comme sur la Lune", $mods.graviteFaible)
            ligneToggle("Super glissade", "wind", "Glissade longue + accélération", $mods.superGlissade)
            ligneToggle("Autopilote", "steeringwheel", "Le jeu évite les obstacles tout seul", $mods.autopilote)
            ligneToggle("Pas de garde", "eye.slash.fill", "Le garde et son chien disparaissent", $mods.pasDeGarde)
            ligneToggle("Commandes inversées", "arrow.left.arrow.right", "Gauche devient droite (défi !)", $mods.commandesInversees)
        }
    }

    private var sectionScore: some View {
        VStack(alignment: .leading, spacing: 4) {
            titreSection("Score et pièces")
            ligneToggle("Score x10", "multiply.circle.fill", "Score multiplié par 10", $mods.scoreX10)
            ligneToggle("Score x100", "bolt.fill", "Score multiplié par 100", $mods.scoreX100)
            ligneToggle("Pluie de pièces", "cloud.rain.fill", "Des pièces partout", $mods.pluieDePieces)
            ligneToggle("Pièces doubles", "2.circle.fill", "Chaque pièce vaut double", $mods.piecesDoubles)
            ligneToggle("Pièces géantes", "circle.circle.fill", "Grosses pièces, valeur x5", $mods.piecesGeantes)
        }
    }

    private var sectionMonde: some View {
        VStack(alignment: .leading, spacing: 4) {
            titreSection("Monde")
            ligneToggle("Aucun obstacle", "checkmark.circle.fill", "Voie libre totale", $mods.aucunObstacle)
            ligneToggle("Turbo permanent", "gauge.with.dots.needle.100percent", "Vitesse x1,5", $mods.turbo)
            ligneToggle("Ralenti", "tortoise.fill", "Tout va plus doucement", $mods.ralenti)
            ligneToggle("Neige", "snowflake", "Il neige sur les voies", $mods.neige)
            ligneToggle("Nuit", "moon.stars.fill", "Ciel de nuit, étoiles et lune", $mods.nuit)
            ligneToggle("Trains dorés", "tram.fill", "Tous les trains en or", $mods.trainsDores)
        }
    }

    private var sectionVisuel: some View {
        VStack(alignment: .leading, spacing: 4) {
            titreSection("Visuel")
            ligneToggle("Personnage géant", "person.fill", "Tu deviens énorme", $mods.geant)
            ligneToggle("Personnage mini", "person.fill", "Tu deviens tout petit", $mods.mini)
            ligneToggle("Mode néon", "lightbulb.fill", "Voies et perso en néon", $mods.neon)
            ligneToggle("Traînée arc-en-ciel", "rainbow", "Arc-en-ciel derrière toi", $mods.arcEnCiel)
        }
    }

    private var sectionSliders: some View {
        VStack(alignment: .leading, spacing: 14) {
            titreSection("Réglages")
            ligneSlider("Vitesse du jeu", valeur: $mods.vitesse, plage: 0.5...2.0,
                        texte: String(format: "x%.1f", mods.vitesse))
            ligneSlider("Hauteur de saut", valeur: $mods.hauteurSaut, plage: 0.6...1.8,
                        texte: String(format: "x%.1f", mods.hauteurSaut))
            ligneSlider("Hauteur caméra", valeur: $mods.camera, plage: 0.0...1.0,
                        texte: "\(Int(mods.camera * 100)) %")
            ligneSlider("Taille du personnage", valeur: $mods.taillePerso, plage: 0.6...1.6,
                        texte: String(format: "x%.1f", mods.taillePerso))
            ligneSlider("Quantité de pièces", valeur: $mods.quantitePieces, plage: 0.5...3.0,
                        texte: String(format: "x%.1f", mods.quantitePieces))
            ligneSlider("Densité d'obstacles", valeur: $mods.densiteObstacles, plage: 0.3...2.0,
                        texte: String(format: "x%.1f", mods.densiteObstacles))
            ligneSlider("Gravité", valeur: $mods.gravite, plage: 0.4...1.6,
                        texte: String(format: "x%.1f", mods.gravite))
        }
    }

    private func titreSection(_ titre: String) -> some View {
        Text(titre)
            .font(.title3.bold())
            .padding(.top, 4)
    }

    private func boutonPreset(_ titre: String, _ icone: String, _ couleurs: [Color],
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(titre, systemImage: icone)
                .font(.headline.bold())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(LinearGradient(colors: couleurs,
                                           startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func ligneToggle(_ titre: String, _ icone: String, _ detail: String,
                             _ valeur: Binding<Bool>) -> some View {
        Toggle(isOn: valeur) {
            HStack(spacing: 12) {
                Image(systemName: icone)
                    .foregroundColor(.purple)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 1) {
                    Text(titre).font(.body.bold())
                    Text(detail).font(.caption).foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 5)
    }

    private func ligneSlider(_ titre: String, valeur: Binding<Double>,
                             plage: ClosedRange<Double>, texte: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(titre).font(.body.bold())
                Spacer()
                Text(texte).font(.body.bold()).foregroundColor(.purple)
            }
            Slider(value: valeur, in: plage)
                .tint(.purple)
        }
    }
}
