import SwiftUI
import UIKit
import AVFoundation

// MARK: - Sons système synthétisés

enum SonRobyOS { case clic, deverrouillage, installation, succes }

final class SonsRobyOS {
    static let partage = SonsRobyOS()
    private let moteur = AVAudioEngine()
    private let lecteur = AVAudioPlayerNode()
    private var pret = false

    static func jouer(_ son: SonRobyOS) { partage.jouer(son) }

    private func preparer() {
        guard !pret else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        moteur.attach(lecteur)
        moteur.connect(lecteur, to: moteur.mainMixerNode,
                       format: AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1))
        try? moteur.start()
        pret = moteur.isRunning
    }

    private func jouer(_ son: SonRobyOS) {
        preparer()
        guard pret else { return }
        let notes: [(Double, Double)]
        switch son {
        case .clic: notes = [(1200, 0.05)]
        case .deverrouillage: notes = [(660, 0.09), (990, 0.12)]
        case .installation: notes = [(523, 0.10), (659, 0.10), (784, 0.14)]
        case .succes: notes = [(784, 0.10), (1047, 0.18)]
        }
        let taux = 44100.0
        let total = notes.reduce(0) { $0 + $1.1 }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: taux, channels: 1),
              let tampon = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: AVAudioFrameCount(total * taux)),
              let canal = tampon.floatChannelData?[0] else { return }
        var position = 0
        for (frequence, duree) in notes {
            let frames = Int(duree * taux)
            for i in 0..<frames {
                let t = Double(i) / taux
                let enveloppe = min(1.0, Double(i) / 400) * max(0.0, 1.0 - Double(i) / Double(frames))
                canal[position + i] = Float(sin(2 * Double.pi * frequence * t) * 0.22 * enveloppe)
            }
            position += frames
        }
        tampon.frameLength = AVAudioFrameCount(position)
        lecteur.scheduleBuffer(tampon, at: nil, options: [], completionHandler: nil)
        if !lecteur.isPlaying { lecteur.play() }
    }
}

// MARK: - Boot spectaculaire

struct BootView: View {
    @State private var progression = 0.0
    @State private var logoVisible = false
    @State private var lettres = 0

    private let particules: [(CGFloat, CGFloat, CGFloat, Double)] = (0..<42).map { i in
        let a = Double(i) * 2.39996
        let r = 60.0 + Double(i % 9) * 34.0
        return (CGFloat(cos(a) * r), CGFloat(sin(a) * r * 1.35),
                CGFloat(2 + (i % 4)), Double(i % 7) * 0.14)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ForEach(Array(particules.enumerated()), id: \.offset) { _, p in
                Circle()
                    .fill(Color.cyan.opacity(0.75))
                    .frame(width: p.2, height: p.2)
                    .offset(x: logoVisible ? p.0 : 0, y: logoVisible ? p.1 : 0)
                    .opacity(logoVisible ? 0.85 : 0)
                    .animation(.easeOut(duration: 1.5).delay(p.3), value: logoVisible)
            }
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .fill(LinearGradient(colors: [Color(red: 0.06, green: 0.36, blue: 0.92),
                                                      Color(red: 0.48, green: 0.20, blue: 0.86),
                                                      Color(red: 0.92, green: 0.28, blue: 0.63)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 132, height: 132)
                        .shadow(color: .purple.opacity(0.65), radius: 34)
                    Text("R")
                        .font(.system(size: 84, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Circle().fill(Color.cyan)
                        .frame(width: 22, height: 22)
                        .offset(x: -42, y: 44)
                }
                .scaleEffect(logoVisible ? 1 : 0.55)
                .blur(radius: logoVisible ? 0 : 14)
                .opacity(logoVisible ? 1 : 0)

                HStack(spacing: 1) {
                    ForEach(Array("RobyOS".enumerated()), id: \.offset) { index, lettre in
                        Text(String(lettre))
                            .font(.system(size: 46, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .opacity(index < lettres ? 1 : 0)
                            .offset(y: index < lettres ? 0 : 14)
                    }
                }
                Text("Version 3.0 · style iOS 18")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.75))
                    .opacity(lettres >= 6 ? 1 : 0)

                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.22)).frame(width: 210, height: 6)
                    Capsule()
                        .fill(LinearGradient(colors: [.cyan, .purple, .pink],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: 210 * progression, height: 6)
                }
                .padding(.top, 16)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.85, dampingFraction: 0.72)) { logoVisible = true }
            for i in 1...6 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35 + Double(i) * 0.11) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { lettres = i }
                }
            }
            withAnimation(.easeInOut(duration: 2.3)) { progression = 1 }
        }
    }
}

// MARK: - Assistant de configuration (premier démarrage)

struct ConfigurationView: View {
    var terminer: () -> Void
    @AppStorage("fondIndex") private var fondIndex = 5
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"
    @State private var etape = 0
    @State private var motBonjour = 0
    @State private var wifiChoisi: String? = nil
    @State private var wifiConnecte = false
    @State private var faceIDScanne = false
    @State private var faceIDOK = false

    private let bonjours = ["Bonjour", "Hello", "Hola", "Hallo", "Ciao", "Olá", "こんにちは"]
    private let reseaux = ["Maison de Roby", "Wi-Fi du voisin", "Box-5G", "iPhone de Roby"]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 22) {
                HStack(spacing: 6) {
                    ForEach(0..<6, id: \.self) { i in
                        Capsule()
                            .fill(i <= etape ? Color.cyan : Color.white.opacity(0.25))
                            .frame(width: i == etape ? 30 : 14, height: 5)
                            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: etape)
                    }
                }
                .padding(.top, 54)

                Spacer()
                contenu
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                Spacer()

                if etape > 0 {
                    Button {
                        SonsRobyOS.jouer(.clic)
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                            if etape < 5 { etape += 1 } else { terminer() }
                        }
                    } label: {
                        Text(etape < 5 ? "Continuer" : "Commencer")
                            .font(.headline).foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .padding(.horizontal, 28)
                    .disabled(etape == 2 && !wifiConnecte)
                    .opacity(etape == 2 && !wifiConnecte ? 0.4 : 1)
                }
                Text("RobyOS est une app qui tourne par-dessus ton vrai iOS — pas une ROM.")
                    .font(.caption2).foregroundColor(.white.opacity(0.55))
                    .padding(.bottom, 26)
            }
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 1.1, repeats: true) { minuteur in
                if etape != 0 { minuteur.invalidate(); return }
                withAnimation(.easeInOut(duration: 0.4)) { motBonjour = (motBonjour + 1) % bonjours.count }
            }
        }
    }

    @ViewBuilder
    private var contenu: some View {
        switch etape {
        case 0:
            VStack(spacing: 18) {
                Text(bonjours[motBonjour])
                    .font(.system(size: 58, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .id(motBonjour)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                Text("Bienvenue sur RobyOS 3.0")
                    .font(.headline).foregroundColor(.white.opacity(0.8))
                Button {
                    SonsRobyOS.jouer(.clic)
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) { etape = 1 }
                } label: {
                    Label("Configurer", systemImage: "arrow.right.circle.fill")
                        .font(.headline).foregroundColor(.black)
                        .padding(.horizontal, 30).padding(.vertical, 15)
                        .background(Color.white).clipShape(Capsule())
                }
            }
        case 1:
            VStack(spacing: 16) {
                titre("Langue", "Choisis ta langue")
                ForEach(["Français", "English", "Español", "Deutsch"], id: \.self) { langue in
                    ligneChoix(langue, choisi: langue == "Français") {}
                }
            }
        case 2:
            VStack(spacing: 16) {
                titre("Wi-Fi", "Choisis un réseau (simulé)")
                ForEach(reseaux, id: \.self) { reseau in
                    ligneChoix(reseau, choisi: wifiChoisi == reseau,
                               detail: wifiChoisi == reseau ? (wifiConnecte ? "Connecté ✓" : "Connexion…") : nil) {
                        wifiChoisi = reseau
                        wifiConnecte = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                            wifiConnecte = true
                            SonsRobyOS.jouer(.succes)
                        }
                    }
                }
            }
        case 3:
            VStack(spacing: 18) {
                titre("Face ID", "Simulation dans RobyOS")
                Image(systemName: faceIDOK ? "checkmark.circle.fill" : "faceid")
                    .font(.system(size: 96, weight: .light))
                    .foregroundColor(faceIDOK ? .green : .cyan)
                    .scaleEffect(faceIDScanne && !faceIDOK ? 1.12 : 1)
                    .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: faceIDScanne)
                Button(faceIDOK ? "Visage enregistré ✓" : "Scanner mon visage") {
                    faceIDScanne = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        faceIDOK = true
                        faceIDScanne = false
                        SonsRobyOS.jouer(.succes)
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                }
                .font(.headline).foregroundColor(.cyan)
                .disabled(faceIDOK)
            }
        case 4:
            VStack(spacing: 16) {
                titre("Fond d'écran", "Choisis ton style")
                HStack(spacing: 12) {
                    ForEach(nomsFonds.indices, id: \.self) { i in
                        Button { fondIndex = i; SonsRobyOS.jouer(.clic) } label: {
                            LinearGradient(colors: couleursFond(i), startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(width: 52, height: 92)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(fondIndex == i ? Color.cyan : Color.clear, lineWidth: 3))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text(nomsFonds[min(max(fondIndex, 0), nomsFonds.count - 1)])
                    .font(.subheadline.weight(.semibold)).foregroundColor(.white.opacity(0.85))
            }
        default:
            VStack(spacing: 16) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 84)).foregroundColor(.green)
                titre("Prêt, \(nomAffiche) !", "RobyOS 3.0 est configuré")
                TextField("Ton nom", text: $nomAffiche)
                    .multilineTextAlignment(.center)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(14)
                    .background(Color.white.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, 44)
            }
        }
    }

    private func titre(_ grand: String, _ petit: String) -> some View {
        VStack(spacing: 6) {
            Text(grand).font(.system(size: 38, weight: .bold, design: .rounded)).foregroundColor(.white)
            Text(petit).font(.subheadline).foregroundColor(.white.opacity(0.75))
        }
    }

    private func ligneChoix(_ texte: String, choisi: Bool, detail: String? = nil,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(texte).font(.headline).foregroundColor(.white)
                Spacer()
                if let detail {
                    Text(detail).font(.caption.weight(.semibold)).foregroundColor(.cyan)
                }
                if choisi {
                    Image(systemName: "checkmark").font(.headline.weight(.bold)).foregroundColor(.cyan)
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 16)
            .background(Color.white.opacity(choisi ? 0.20 : 0.10))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 28)
    }
}

// MARK: - Notifications

struct NotifRoby: Identifiable {
    var id = UUID()
    var app: AppKind
    var titre: String
    var texte: String
    var quand: String
}

let notificationsRobyOS: [NotifRoby] = [
    NotifRoby(app: .messages, titre: "Messages", texte: "RobyOS 3.0 est prêt, effet wow garanti ✨", quand: "maintenant"),
    NotifRoby(app: .dopamine, titre: "Dopamine", texte: "Jailbreak simulé prêt à lancer (dans RobyOS).", quand: "il y a 5 min"),
    NotifRoby(app: .installer, titre: "IPA Installer", texte: "Importe un vrai .ipa, je lis son nom et son icône !", quand: "il y a 12 min"),
    NotifRoby(app: .meteo, titre: "Météo", texte: "Soleil et 24° dans RobyOS aujourd'hui.", quand: "il y a 1 h"),
]

struct CarteNotification: View {
    var notif: NotifRoby
    var body: some View {
        HStack(spacing: 12) {
            Image(notif.app.iconeAsset).resizable().scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(notif.titre).font(.subheadline.weight(.bold)).foregroundColor(.white)
                    Spacer()
                    Text(notif.quand).font(.caption2).foregroundColor(.white.opacity(0.7))
                }
                Text(notif.texte).font(.subheadline).foregroundColor(.white.opacity(0.92))
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(13)
        .background(Color.white.opacity(0.24))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct CentreNotifications: View {
    var fermer: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { fermer() }
            VStack(spacing: 12) {
                BarreStatut()
                Text("Notifications").font(.title2.weight(.bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                ForEach(notificationsRobyOS) { notif in
                    CarteNotification(notif: notif).padding(.horizontal, 16)
                }
                Button("Fermer", action: fermer)
                    .font(.headline).foregroundColor(.white)
                    .padding(.horizontal, 24).padding(.vertical, 11)
                    .background(Color.white.opacity(0.25)).clipShape(Capsule())
                Spacer()
            }
            .padding(.top, 10)
        }
    }
}

// MARK: - Spotlight

struct SpotlightView: View {
    var ouvrir: (AppKind) -> Void
    var ouvrirInstallee: (AppInstallee) -> Void
    var fermer: () -> Void
    @AppStorage("ipaInstalleesJSON") private var json = ""
    @State private var recherche = ""
    @FocusState private var focus: Bool

    private var appsFiltrees: [AppKind] {
        let q = recherche.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return AppKind.allCases }
        return AppKind.allCases.filter { $0.titre.lowercased().contains(q) }
    }
    private var installeesFiltrees: [AppInstallee] {
        let q = recherche.trimmingCharacters(in: .whitespaces).lowercased()
        let toutes = appsInstallees(depuis: json)
        if q.isEmpty { return toutes }
        return toutes.filter { $0.nom.lowercased().contains(q) }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { fermer() }
            VStack(spacing: 16) {
                BarreStatut()
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(.white.opacity(0.8))
                    TextField("Rechercher une app", text: $recherche)
                        .foregroundColor(.white)
                        .focused($focus)
                        .autocorrectionDisabled(true)
                    Button("Annuler", action: fermer)
                        .font(.subheadline.weight(.semibold)).foregroundColor(.cyan)
                }
                .padding(14)
                .background(Color.white.opacity(0.20))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal, 18)

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 22) {
                        ForEach(appsFiltrees) { app in
                            BoutonApp(app: app, taille: 58) { ouvrir(app) }
                        }
                        ForEach(installeesFiltrees) { app in
                            Button { ouvrirInstallee(app) } label: {
                                VStack(spacing: 5) {
                                    IconeInstallee(app: app, taille: 58)
                                    Text(app.nom).font(.caption.weight(.medium))
                                        .foregroundColor(.white).lineLimit(1)
                                }
                            }
                            .buttonStyle(StyleAppuiElastique())
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 40)
                    if appsFiltrees.isEmpty && installeesFiltrees.isEmpty {
                        Text("Aucune app trouvée pour « \(recherche) »")
                            .foregroundColor(.white.opacity(0.85)).padding(.top, 30)
                    }
                }
            }
            .padding(.top, 10)
        }
        .onAppear { focus = true }
    }
}

// MARK: - Multitâche

struct MultitacheView: View {
    var recentes: [AppKind]
    var ouvrir: (AppKind) -> Void
    var fermer: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { fermer() }
            VStack(spacing: 18) {
                BarreStatut()
                Text("Apps récentes").font(.title2.weight(.bold)).foregroundColor(.white)
                if recentes.isEmpty {
                    Text("Ouvre une app, elle apparaîtra ici.")
                        .foregroundColor(.white.opacity(0.85))
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(recentes) { app in
                            Button { ouvrir(app) } label: {
                                VStack(spacing: 12) {
                                    Image(app.iconeAsset).resizable().scaledToFill()
                                        .frame(width: 84, height: 84)
                                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    Text(app.titre).font(.headline).foregroundColor(.white)
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(LinearGradient(colors: app.couleurs,
                                                             startPoint: .top, endPoint: .bottom))
                                        .frame(width: 150, height: 210)
                                        .overlay(Image(app.iconeAsset).resizable().scaledToFill()
                                            .frame(width: 64, height: 64)
                                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous)))
                                        .shadow(color: .black.opacity(0.4), radius: 14, y: 8)
                                }
                            }
                            .buttonStyle(StyleAppuiElastique())
                        }
                    }
                    .padding(.horizontal, 24)
                }
                Button("Fermer", action: fermer)
                    .font(.headline).foregroundColor(.white)
                    .padding(.horizontal, 24).padding(.vertical, 11)
                    .background(Color.white.opacity(0.25)).clipShape(Capsule())
                Spacer()
            }
            .padding(.top, 10)
        }
    }
}

// MARK: - Dynamic Island simulée

struct DynamicIsland: View {
    @State private var ouverte = false
    @State private var onde = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { ouverte.toggle() }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 10) {
                Image("IconeMusique").resizable().scaledToFill()
                    .frame(width: ouverte ? 40 : 20, height: ouverte ? 40 : 20)
                    .clipShape(RoundedRectangle(cornerRadius: ouverte ? 10 : 6, style: .continuous))
                if ouverte {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Neon Nights").font(.subheadline.weight(.bold)).foregroundColor(.white)
                        Text("RobyOS FM · en lecture").font(.caption).foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    HStack(spacing: 3) {
                        ForEach(0..<4, id: \.self) { i in
                            Capsule().fill(Color.green)
                                .frame(width: 4, height: onde ? CGFloat(8 + i * 5) : CGFloat(18 - i * 4))
                        }
                    }
                    .animation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true), value: onde)
                } else {
                    HStack(spacing: 2) {
                        ForEach(0..<3, id: \.self) { _ in
                            Capsule().fill(Color.green).frame(width: 3, height: 10)
                        }
                    }
                }
            }
            .padding(.horizontal, ouverte ? 16 : 12)
            .frame(width: ouverte ? 320 : 128, height: ouverte ? 72 : 34)
            .background(Color.black)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.45), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
        .onAppear { onde = true }
    }
}

// MARK: - Widgets vivants

struct WidgetAnalogique: View {
    var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { contexte in
            let cal = Calendar.current
            let h = Double(cal.component(.hour, from: contexte.date) % 12)
            let m = Double(cal.component(.minute, from: contexte.date))
            let s = Double(cal.component(.second, from: contexte.date))
            ZStack {
                Circle().fill(Color.black.opacity(0.55))
                ForEach(0..<12, id: \.self) { i in
                    Capsule().fill(Color.white.opacity(0.85))
                        .frame(width: 3, height: i % 3 == 0 ? 9 : 5)
                        .offset(y: -34)
                        .rotationEffect(.degrees(Double(i) * 30))
                }
                Capsule().fill(Color.white).frame(width: 5, height: 24)
                    .offset(y: -10).rotationEffect(.degrees(h * 30 + m * 0.5))
                Capsule().fill(Color.white).frame(width: 4, height: 34)
                    .offset(y: -15).rotationEffect(.degrees(m * 6))
                Capsule().fill(Color.orange).frame(width: 2, height: 38)
                    .offset(y: -14).rotationEffect(.degrees(s * 6))
                Circle().fill(Color.orange).frame(width: 7, height: 7)
            }
            .frame(width: 84, height: 84)
        }
    }
}

struct WidgetMeteoMini: View {
    var body: some View {
        HStack(spacing: 10) {
            Image("IconeMeteo").resizable().scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text("24°").font(.title3.weight(.bold)).foregroundColor(.white)
                Text("Ensoleillé · RobyOS").font(.caption).foregroundColor(.white.opacity(0.85))
            }
            Spacer()
        }
        .padding(12)
        .background(Color.black.opacity(0.25))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
