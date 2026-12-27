import SwiftUI
import UIKit

// MARK: - App Jeux : 6 jeux vraiment jouables dans RobyOS

enum JeuChoisi: String, CaseIterable, Identifiable {
    case snake, morpion, memory, taupe, ppc, devine
    var id: String { rawValue }
    var titre: String {
        switch self {
        case .snake: return "Snake"
        case .morpion: return "Morpion"
        case .memory: return "Memory"
        case .taupe: return "Tape-taupe"
        case .ppc: return "Pierre-papier-ciseaux"
        case .devine: return "Devine le nombre"
        }
    }
    var description: String {
        switch self {
        case .snake: return "Mange les pommes, évite les murs et ta queue."
        case .morpion: return "Bats l’IA de RobyOS, tu joues les X."
        case .memory: return "Retrouve les 6 paires en un minimum de coups."
        case .taupe: return "Tape la taupe le plus vite possible en 30 s."
        case .ppc: return "Pierre, papier ou ciseaux contre RobyOS."
        case .devine: return "Trouve le nombre entre 1 et 100."
        }
    }
    var symbole: String {
        switch self {
        case .snake: return "scribble.variable"
        case .morpion: return "xmark.circle.fill"
        case .memory: return "rectangle.on.rectangle.angled.fill"
        case .taupe: return "pawprint.fill"
        case .ppc: return "scissors"
        case .devine: return "questionmark.circle.fill"
        }
    }
    var couleurs: [Color] {
        switch self {
        case .snake: return [.green, .teal]
        case .morpion: return [.blue, .indigo]
        case .memory: return [.purple, .pink]
        case .taupe: return [.orange, .brown]
        case .ppc: return [.red, .orange]
        case .devine: return [.cyan, .blue]
        }
    }
}

struct JeuxView: View {
    @State private var jeu: JeuChoisi? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.08, green: 0.05, blue: 0.20),
                                    Color(red: 0.20, green: 0.08, blue: 0.35)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            if let jeu {
                VStack(spacing: 12) {
                    HStack {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { self.jeu = nil }
                        } label: {
                            Label("Jeux", systemImage: "chevron.left")
                                .font(.headline).foregroundColor(.cyan)
                        }
                        Spacer()
                        Text(jeu.titre).font(.headline).foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 70, height: 1)
                    }
                    .padding(.horizontal, 18)
                    contenu(jeu)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        Text("6 jeux, records sauvegardés sur ton iPhone.")
                            .font(.subheadline).foregroundColor(.white.opacity(0.75))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(JeuChoisi.allCases) { j in
                            Button {
                                SonsRobyOS.jouer(.clic)
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.85)) { jeu = j }
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(LinearGradient(colors: j.couleurs, startPoint: .top, endPoint: .bottom))
                                            .frame(width: 58, height: 58)
                                        Image(systemName: j.symbole)
                                            .font(.title2.weight(.semibold)).foregroundColor(.white)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(j.titre).font(.headline).foregroundColor(.white)
                                        Text(j.description).font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                            .multilineTextAlignment(.leading)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding(14)
                                .background(Color.white.opacity(0.09))
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            }
                            .buttonStyle(StyleAppuiElastique())
                        }
                    }
                    .padding(18)
                    .padding(.bottom, 44)
                }
            }
        }
    }

    @ViewBuilder
    private func contenu(_ jeu: JeuChoisi) -> some View {
        switch jeu {
        case .snake: SnakeView()
        case .morpion: MorpionView()
        case .memory: MemoryView()
        case .taupe: TapeTaupeView()
        case .ppc: PierrePapierCiseauxView()
        case .devine: DevineNombreView()
        }
    }
}

private func boutonJeu(_ titre: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(titre)
            .font(.headline).foregroundColor(.white)
            .padding(.horizontal, 26).padding(.vertical, 13)
            .background(Color.blue)
            .clipShape(Capsule())
    }
    .buttonStyle(StyleAppuiElastique())
}

private func texteScoreJeu(_ texte: String) -> some View {
    Text(texte)
        .font(.headline).foregroundColor(.white)
        .multilineTextAlignment(.center)
}

// MARK: - Snake

struct PointJeu: Hashable { var x: Int; var y: Int }

struct SnakeView: View {
    private let tailleGrille = 14
    @State private var serpent: [PointJeu] = [PointJeu(x: 7, y: 7), PointJeu(x: 6, y: 7), PointJeu(x: 5, y: 7)]
    @State private var direction = PointJeu(x: 1, y: 0)
    @State private var directionDemandee = PointJeu(x: 1, y: 0)
    @State private var pomme = PointJeu(x: 10, y: 7)
    @State private var score = 0
    @State private var enCours = false
    @State private var fini = false
    @AppStorage("jeuxRecordSnake") private var record = 0
    private let minuteur = Timer.publish(every: 0.30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            texteScoreJeu("Score : \(score)   •   Record : \(record)")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: tailleGrille), spacing: 1) {
                ForEach(0..<(tailleGrille * tailleGrille), id: \.self) { i in
                    let p = PointJeu(x: i % tailleGrille, y: i / tailleGrille)
                    Rectangle()
                        .fill(couleurCase(p))
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                }
            }
            .padding(10)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.horizontal, 18)
            .gesture(DragGesture(minimumDistance: 24).onEnded { v in
                if abs(v.translation.width) > abs(v.translation.height) {
                    demander(v.translation.width > 0 ? PointJeu(x: 1, y: 0) : PointJeu(x: -1, y: 0))
                } else {
                    demander(v.translation.height > 0 ? PointJeu(x: 0, y: 1) : PointJeu(x: 0, y: -1))
                }
            })

            if fini {
                texteScoreJeu("Partie terminée ! Score : \(score)")
            }
            if !enCours {
                boutonJeu(fini ? "Rejouer" : "Commencer") { demarrer() }
            } else {
                VStack(spacing: 8) {
                    fleche("arrow.up") { demander(PointJeu(x: 0, y: -1)) }
                    HStack(spacing: 44) {
                        fleche("arrow.left") { demander(PointJeu(x: -1, y: 0)) }
                        fleche("arrow.down") { demander(PointJeu(x: 0, y: 1)) }
                        fleche("arrow.right") { demander(PointJeu(x: 1, y: 0)) }
                    }
                }
                Text("Flèches ou glisse ton doigt sur la grille.")
                    .font(.caption).foregroundColor(.white.opacity(0.65))
            }
            Spacer(minLength: 30)
        }
        .onReceive(minuteur) { _ in pas() }
    }

    private func fleche(_ symbole: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbole)
                .font(.title3.weight(.bold)).foregroundColor(.white)
                .frame(width: 56, height: 48)
                .background(Color.white.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(StyleAppuiElastique())
    }

    private func couleurCase(_ p: PointJeu) -> Color {
        if p == serpent.first { return .green }
        if serpent.contains(p) { return Color.green.opacity(0.65) }
        if p == pomme { return .red }
        return Color.white.opacity(0.07)
    }

    private func demander(_ d: PointJeu) {
        if d.x == -direction.x && d.y == -direction.y { return }
        directionDemandee = d
    }

    private func demarrer() {
        serpent = [PointJeu(x: 7, y: 7), PointJeu(x: 6, y: 7), PointJeu(x: 5, y: 7)]
        direction = PointJeu(x: 1, y: 0)
        directionDemandee = direction
        score = 0
        fini = false
        placerPomme()
        enCours = true
    }

    private func placerPomme() {
        var p = PointJeu(x: Int.random(in: 0..<tailleGrille), y: Int.random(in: 0..<tailleGrille))
        while serpent.contains(p) {
            p = PointJeu(x: Int.random(in: 0..<tailleGrille), y: Int.random(in: 0..<tailleGrille))
        }
        pomme = p
    }

    private func pas() {
        guard enCours, let tete = serpent.first else { return }
        direction = directionDemandee
        let nouvelle = PointJeu(x: tete.x + direction.x, y: tete.y + direction.y)
        if nouvelle.x < 0 || nouvelle.y < 0 || nouvelle.x >= tailleGrille || nouvelle.y >= tailleGrille
            || serpent.contains(nouvelle) {
            enCours = false
            fini = true
            if score > record { record = score }
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }
        serpent.insert(nouvelle, at: 0)
        if nouvelle == pomme {
            score += 10
            if score > record { record = score }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            placerPomme()
        } else {
            serpent.removeLast()
        }
    }
}

// MARK: - Morpion contre l'IA

struct MorpionView: View {
    @State private var cases: [String] = Array(repeating: "", count: 9)
    @State private var message = "À toi de jouer (X)"
    @State private var terminee = false
    @AppStorage("jeuxMorpionVictoires") private var victoires = 0
    @AppStorage("jeuxMorpionDefaites") private var defaites = 0
    @AppStorage("jeuxMorpionNuls") private var nuls = 0
    private let lignes = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]

    var body: some View {
        VStack(spacing: 16) {
            texteScoreJeu("Victoires : \(victoires)  •  Défaites : \(defaites)  •  Nuls : \(nuls)")
            texteScoreJeu(message)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(0..<9, id: \.self) { i in
                    Button { jouer(i) } label: {
                        Text(cases[i])
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundColor(cases[i] == "X" ? .cyan : .pink)
                            .frame(maxWidth: .infinity, minHeight: 92)
                            .background(Color.white.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(StyleAppuiElastique())
                }
            }
            .padding(.horizontal, 24)
            boutonJeu("Nouvelle partie") { recommencer() }
            Spacer(minLength: 30)
        }
    }

    private func gagnant(_ plateau: [String]) -> String? {
        for ligne in lignes {
            let a = plateau[ligne[0]]
            if !a.isEmpty && a == plateau[ligne[1]] && a == plateau[ligne[2]] { return a }
        }
        return nil
    }

    private func jouer(_ i: Int) {
        guard !terminee, cases[i].isEmpty else { return }
        cases[i] = "X"
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if verifierFin() { return }
        message = "RobyOS réfléchit…"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard !terminee else { return }
            if let coup = coupIA() { cases[coup] = "O" }
            if !verifierFin() { message = "À toi de jouer (X)" }
        }
    }

    private func verifierFin() -> Bool {
        if let g = gagnant(cases) {
            terminee = true
            if g == "X" { victoires += 1; message = "Tu as gagné, bravo Roby !" }
            else { defaites += 1; message = "RobyOS gagne cette fois." }
            SonsRobyOS.jouer(.succes)
            return true
        }
        if !cases.contains("") {
            terminee = true
            nuls += 1
            message = "Match nul !"
            return true
        }
        return false
    }

    private func coupIA() -> Int? {
        let libres = cases.indices.filter { cases[$0].isEmpty }
        guard !libres.isEmpty else { return nil }
        for symbole in ["O", "X"] {
            for i in libres {
                var copie = cases
                copie[i] = symbole
                if gagnant(copie) == symbole { return i }
            }
        }
        if cases[4].isEmpty { return 4 }
        let coins = [0, 2, 6, 8].filter { cases[$0].isEmpty }
        if let coin = coins.randomElement() { return coin }
        return libres.randomElement()
    }

    private func recommencer() {
        cases = Array(repeating: "", count: 9)
        terminee = false
        message = "À toi de jouer (X)"
    }
}

// MARK: - Memory

struct CarteMemoire: Identifiable {
    var id = UUID()
    var symbole: String
    var retournee = false
    var trouvee = false
}

struct MemoryView: View {
    private let symboles = ["star.fill", "heart.fill", "bolt.fill", "moon.fill", "sun.max.fill", "cloud.fill"]
    @State private var cartes: [CarteMemoire] = []
    @State private var coups = 0
    @State private var verrou = false
    @AppStorage("jeuxMemoryRecord") private var record = 0

    private var gagne: Bool { !cartes.isEmpty && cartes.allSatisfy(\.trouvee) }

    var body: some View {
        VStack(spacing: 16) {
            texteScoreJeu(gagne ? "Gagné en \(coups) coups !"
                                : "Coups : \(coups)" + (record > 0 ? "   •   Record : \(record) coups" : ""))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                ForEach(cartes) { carte in
                    Button { toucher(carte.id) } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(carte.trouvee ? Color.green.opacity(0.75)
                                      : (carte.retournee ? Color.white : Color.purple.opacity(0.85)))
                                .frame(minHeight: 96)
                            Image(systemName: carte.retournee || carte.trouvee ? carte.symbole : "questionmark")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(carte.retournee && !carte.trouvee ? .purple : .white)
                        }
                    }
                    .buttonStyle(StyleAppuiElastique())
                }
            }
            .padding(.horizontal, 24)
            boutonJeu("Mélanger et recommencer") { demarrer() }
            Spacer(minLength: 30)
        }
        .onAppear { if cartes.isEmpty { demarrer() } }
    }

    private func demarrer() {
        cartes = (symboles + symboles).shuffled().map { CarteMemoire(symbole: $0) }
        coups = 0
        verrou = false
    }

    private func toucher(_ id: UUID) {
        guard !verrou, let index = cartes.firstIndex(where: { $0.id == id }),
              !cartes[index].retournee, !cartes[index].trouvee else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { cartes[index].retournee = true }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let ouvertes = cartes.indices.filter { cartes[$0].retournee && !cartes[$0].trouvee }
        guard ouvertes.count == 2 else { return }
        coups += 1
        verrou = true
        let a = ouvertes[0], b = ouvertes[1]
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                if cartes[a].symbole == cartes[b].symbole {
                    cartes[a].trouvee = true
                    cartes[b].trouvee = true
                } else {
                    cartes[a].retournee = false
                    cartes[b].retournee = false
                }
            }
            verrou = false
            if gagne {
                if record == 0 || coups < record { record = coups }
                SonsRobyOS.jouer(.succes)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }
}

// MARK: - Tape-taupe

struct TapeTaupeView: View {
    @State private var position = 4
    @State private var score = 0
    @State private var ticks = 0
    @State private var enCours = false
    @AppStorage("jeuxRecordTaupe") private var record = 0
    private let minuteur = Timer.publish(every: 0.8, on: .main, in: .common).autoconnect()

    private var tempsRestant: Int { max(0, 30 - Int(Double(ticks) * 0.8)) }

    var body: some View {
        VStack(spacing: 16) {
            texteScoreJeu(enCours ? "Score : \(score)   •   Temps : \(tempsRestant) s"
                                  : "Score : \(score)   •   Record : \(record)")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                ForEach(0..<9, id: \.self) { i in
                    Button { taper(i) } label: {
                        ZStack {
                            Circle().fill(Color.black.opacity(0.45))
                                .frame(minHeight: 96)
                            if enCours && i == position {
                                Circle().fill(Color.brown)
                                    .frame(width: 74, height: 74)
                                    .overlay(Image(systemName: "pawprint.fill")
                                        .font(.title).foregroundColor(.white))
                                    .transition(.scale)
                            }
                        }
                    }
                    .buttonStyle(StyleAppuiElastique())
                }
            }
            .padding(.horizontal, 24)
            if !enCours {
                boutonJeu(score > 0 ? "Rejouer (30 s)" : "Commencer (30 s)") {
                    score = 0
                    ticks = 0
                    position = Int.random(in: 0..<9)
                    enCours = true
                }
            }
            Spacer(minLength: 30)
        }
        .onReceive(minuteur) { _ in
            guard enCours else { return }
            ticks += 1
            if tempsRestant <= 0 {
                enCours = false
                if score > record { record = score }
                SonsRobyOS.jouer(.succes)
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    position = Int.random(in: 0..<9)
                }
            }
        }
    }

    private func taper(_ i: Int) {
        guard enCours else { return }
        if i == position {
            score += 1
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                position = Int.random(in: 0..<9)
            }
        } else {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }
}

// MARK: - Pierre-papier-ciseaux

struct PierrePapierCiseauxView: View {
    private let choix = [("Pierre", "circle.fill"), ("Papier", "doc.fill"), ("Ciseaux", "scissors")]
    @State private var monChoix: String? = nil
    @State private var choixIA: String? = nil
    @State private var message = "Choisis ton coup !"
    @AppStorage("jeuxPPCVictoires") private var victoires = 0
    @AppStorage("jeuxPPCManches") private var manches = 0

    var body: some View {
        VStack(spacing: 18) {
            texteScoreJeu("Victoires : \(victoires) / \(manches) manches")
            HStack(spacing: 28) {
                VStack(spacing: 6) {
                    Text("Toi").font(.caption.weight(.bold)).foregroundColor(.white.opacity(0.7))
                    Image(systemName: symbole(monChoix))
                        .font(.system(size: 54)).foregroundColor(.cyan)
                        .frame(width: 92, height: 92)
                        .background(Color.white.opacity(0.10))
                        .clipShape(Circle())
                    Text(monChoix ?? "—").foregroundColor(.white).font(.subheadline.weight(.semibold))
                }
                Text("VS").font(.title2.weight(.heavy)).foregroundColor(.white.opacity(0.6))
                VStack(spacing: 6) {
                    Text("RobyOS").font(.caption.weight(.bold)).foregroundColor(.white.opacity(0.7))
                    Image(systemName: symbole(choixIA))
                        .font(.system(size: 54)).foregroundColor(.pink)
                        .frame(width: 92, height: 92)
                        .background(Color.white.opacity(0.10))
                        .clipShape(Circle())
                    Text(choixIA ?? "—").foregroundColor(.white).font(.subheadline.weight(.semibold))
                }
            }
            texteScoreJeu(message)
            HStack(spacing: 14) {
                ForEach(choix, id: \.0) { nom, symbole in
                    Button { jouer(nom) } label: {
                        VStack(spacing: 7) {
                            Image(systemName: symbole).font(.title)
                            Text(nom).font(.caption.weight(.bold))
                        }
                        .foregroundColor(.white)
                        .frame(width: 96, height: 86)
                        .background(LinearGradient(colors: [.red, .orange], startPoint: .top, endPoint: .bottom))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(StyleAppuiElastique())
                }
            }
            Spacer(minLength: 30)
        }
        .padding(.horizontal, 18)
    }

    private func symbole(_ nom: String?) -> String {
        choix.first(where: { $0.0 == nom })?.1 ?? "questionmark.circle.fill"
    }

    private func jouer(_ nom: String) {
        monChoix = nom
        let ia = choix.randomElement()?.0 ?? "Pierre"
        choixIA = ia
        manches += 1
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if nom == ia {
            message = "Égalité ! Rejoue."
        } else if (nom == "Pierre" && ia == "Ciseaux")
                    || (nom == "Papier" && ia == "Pierre")
                    || (nom == "Ciseaux" && ia == "Papier") {
            victoires += 1
            message = "Tu gagnes, \(nom) bat \(ia.lowercased()) !"
            SonsRobyOS.jouer(.succes)
        } else {
            message = "RobyOS gagne, \(ia.lowercased()) bat \(nom.lowercased())."
        }
    }
}

// MARK: - Devine le nombre

struct DevineNombreView: View {
    @State private var cible = Int.random(in: 1...100)
    @State private var saisie = ""
    @State private var essais = 0
    @State private var mini = 1
    @State private var maxi = 100
    @State private var message = "Je pense à un nombre entre 1 et 100…"
    @State private var trouve = false
    @AppStorage("jeuxDevineRecord") private var record = 0

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: trouve ? "checkmark.seal.fill" : "questionmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(trouve ? .green : .cyan)
            texteScoreJeu(message)
            texteScoreJeu("Entre \(mini) et \(maxi)   •   Essais : \(essais)"
                          + (record > 0 ? "   •   Record : \(record)" : ""))
            HStack(spacing: 10) {
                TextField("Ton nombre", text: $saisie)
                    .keyboardType(.numberPad)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(14)
                    .background(Color.white.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .foregroundColor(.white)
                boutonJeu("Valider") { valider() }
            }
            .padding(.horizontal, 24)
            boutonJeu("Nouveau nombre") { recommencer() }
            Spacer(minLength: 30)
        }
        .padding(.horizontal, 18)
    }

    private func valider() {
        guard !trouve, let nombre = Int(saisie.trimmingCharacters(in: .whitespaces)),
              (1...100).contains(nombre) else {
            if !trouve { message = "Écris un nombre entre 1 et 100." }
            return
        }
        saisie = ""
        essais += 1
        if nombre == cible {
            trouve = true
            message = "Bravo Roby ! C’était \(cible), trouvé en \(essais) essai\(essais > 1 ? "s" : "") !"
            if record == 0 || essais < record { record = essais }
            SonsRobyOS.jouer(.succes)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else if nombre < cible {
            mini = max(mini, nombre + 1)
            message = "Plus grand que \(nombre) !"
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else {
            maxi = min(maxi, nombre - 1)
            message = "Plus petit que \(nombre) !"
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }

    private func recommencer() {
        cible = Int.random(in: 1...100)
        saisie = ""
        essais = 0
        mini = 1
        maxi = 100
        trouve = false
        message = "Je pense à un nombre entre 1 et 100…"
    }
}
