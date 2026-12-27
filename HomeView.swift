import SwiftUI
import UIKit
import AVFoundation

// MARK: - Modèle

enum AppKind: String, CaseIterable, Identifiable {
    case notes, calculatrice, horloge, meteo, photos, safari, messages, reglages, telephone
    case dopamine, tweaks, musique, appstore, sante, cartes, fichiers, rappels, calendrier, camera, mail, installer
    case jeux, contacts, podcasts, livres, bourse, maison, raccourcis, traduire, boussole
    var id: String { rawValue }

    var titre: String {
        switch self {
        case .notes: return "Notes"
        case .calculatrice: return "Calculatrice"
        case .horloge: return "Horloge"
        case .meteo: return "Météo"
        case .photos: return "Photos"
        case .safari: return "Safari"
        case .messages: return "Messages"
        case .reglages: return "Réglages"
        case .telephone: return "Téléphone"
        case .dopamine: return "Dopamine"
        case .tweaks: return "Tweaks"
        case .musique: return "Musique"
        case .appstore: return "App Store"
        case .sante: return "Santé"
        case .cartes: return "Cartes"
        case .fichiers: return "Fichiers"
        case .rappels: return "Rappels"
        case .calendrier: return "Calendrier"
        case .camera: return "Appareil photo"
        case .mail: return "Mail"
        case .installer: return "IPA Installer"
        case .jeux: return "Jeux"
        case .contacts: return "Contacts"
        case .podcasts: return "Podcasts"
        case .livres: return "Livres"
        case .bourse: return "Bourse"
        case .maison: return "Maison"
        case .raccourcis: return "Raccourcis"
        case .traduire: return "Traduire"
        case .boussole: return "Boussole"
        }
    }

    var symbole: String {
        switch self {
        case .notes: return "note.text"
        case .calculatrice: return "plusminus.circle.fill"
        case .horloge: return "clock.fill"
        case .meteo: return "cloud.sun.fill"
        case .photos: return "photo.on.rectangle.angled"
        case .safari: return "safari.fill"
        case .messages: return "message.fill"
        case .reglages: return "gearshape.fill"
        case .telephone: return "phone.fill"
        case .dopamine: return "drop.fill"
        case .tweaks: return "paintbrush.fill"
        case .musique: return "music.note"
        case .appstore: return "a.square.fill"
        case .sante: return "heart.fill"
        case .cartes: return "map.fill"
        case .fichiers: return "folder.fill"
        case .rappels: return "list.bullet.circle.fill"
        case .calendrier: return "calendar"
        case .camera: return "camera.fill"
        case .mail: return "envelope.fill"
        case .installer: return "shippingbox.fill"
        case .jeux: return "gamecontroller.fill"
        case .contacts: return "person.crop.circle.fill"
        case .podcasts: return "waveform.circle.fill"
        case .livres: return "books.vertical.fill"
        case .bourse: return "chart.bar.fill"
        case .maison: return "house.fill"
        case .raccourcis: return "bolt.circle.fill"
        case .traduire: return "globe"
        case .boussole: return "location.north.circle.fill"
        }
    }

    var couleurs: [Color] {
        switch self {
        case .notes: return [Color(red: 1.0, green: 0.85, blue: 0.25), Color(red: 1.0, green: 0.65, blue: 0.10)]
        case .calculatrice: return [Color(red: 0.25, green: 0.25, blue: 0.28), Color(red: 0.05, green: 0.05, blue: 0.07)]
        case .horloge: return [Color(red: 0.15, green: 0.15, blue: 0.18), Color(red: 0.35, green: 0.35, blue: 0.42)]
        case .meteo: return [Color(red: 0.20, green: 0.55, blue: 1.0), Color(red: 0.35, green: 0.80, blue: 1.0)]
        case .photos: return [Color(red: 0.98, green: 0.98, blue: 1.0), Color(red: 0.85, green: 0.88, blue: 0.95)]
        case .safari: return [Color(red: 0.15, green: 0.55, blue: 1.0), Color(red: 0.55, green: 0.85, blue: 1.0)]
        case .messages: return [Color(red: 0.35, green: 0.90, blue: 0.40), Color(red: 0.10, green: 0.75, blue: 0.30)]
        case .reglages: return [Color(red: 0.65, green: 0.68, blue: 0.72), Color(red: 0.42, green: 0.45, blue: 0.50)]
        case .telephone: return [Color(red: 0.35, green: 0.90, blue: 0.40), Color(red: 0.08, green: 0.70, blue: 0.28)]
        case .dopamine: return [Color(red: 0.12, green: 0.12, blue: 0.18), Color(red: 0.05, green: 0.05, blue: 0.10)]
        case .tweaks: return [Color(red: 0.35, green: 0.20, blue: 0.75), Color(red: 0.75, green: 0.25, blue: 0.85)]
        case .musique: return [Color(red: 0.98, green: 0.30, blue: 0.45), Color(red: 0.85, green: 0.15, blue: 0.35)]
        case .appstore: return [Color(red: 0.10, green: 0.45, blue: 1.0), Color(red: 0.25, green: 0.75, blue: 1.0)]
        case .sante: return [Color(red: 1.0, green: 0.30, blue: 0.40), Color(red: 0.90, green: 0.15, blue: 0.30)]
        case .cartes: return [Color(red: 0.45, green: 0.85, blue: 0.45), Color(red: 0.20, green: 0.65, blue: 0.35)]
        case .fichiers: return [Color(red: 0.30, green: 0.65, blue: 1.0), Color(red: 0.15, green: 0.45, blue: 0.95)]
        case .rappels: return [Color(red: 1.0, green: 0.60, blue: 0.15), Color(red: 0.95, green: 0.45, blue: 0.10)]
        case .calendrier: return [Color(red: 1.0, green: 0.35, blue: 0.35), Color(red: 0.92, green: 0.92, blue: 0.95)]
        case .camera: return [Color(red: 0.45, green: 0.47, blue: 0.52), Color(red: 0.20, green: 0.21, blue: 0.25)]
        case .mail: return [Color(red: 0.20, green: 0.55, blue: 1.0), Color(red: 0.35, green: 0.75, blue: 1.0)]
        case .installer: return [Color(red: 0.05, green: 0.55, blue: 0.60), Color(red: 0.05, green: 0.30, blue: 0.55)]
        case .jeux: return [Color(red: 0.55, green: 0.20, blue: 0.95), Color(red: 0.95, green: 0.30, blue: 0.65)]
        case .contacts: return [Color(red: 0.55, green: 0.58, blue: 0.65), Color(red: 0.32, green: 0.35, blue: 0.42)]
        case .podcasts: return [Color(red: 0.65, green: 0.30, blue: 0.95), Color(red: 0.40, green: 0.15, blue: 0.80)]
        case .livres: return [Color(red: 1.0, green: 0.55, blue: 0.15), Color(red: 0.92, green: 0.35, blue: 0.10)]
        case .bourse: return [Color(red: 0.10, green: 0.75, blue: 0.45), Color(red: 0.05, green: 0.50, blue: 0.35)]
        case .maison: return [Color(red: 1.0, green: 0.75, blue: 0.20), Color(red: 0.98, green: 0.55, blue: 0.15)]
        case .raccourcis: return [Color(red: 0.15, green: 0.25, blue: 0.85), Color(red: 0.55, green: 0.25, blue: 0.95)]
        case .traduire: return [Color(red: 0.10, green: 0.60, blue: 0.95), Color(red: 0.10, green: 0.35, blue: 0.85)]
        case .boussole: return [Color(red: 0.95, green: 0.30, blue: 0.30), Color(red: 0.75, green: 0.15, blue: 0.25)]
        }
    }

    var symboleSombre: Bool { self == .photos || self == .notes || self == .calendrier }

}

func couleursFond(_ index: Int) -> [Color] {
    switch index {
    case 1: return [Color(red: 0.05, green: 0.10, blue: 0.35), Color(red: 0.35, green: 0.15, blue: 0.65), Color(red: 0.90, green: 0.35, blue: 0.55)]
    case 2: return [Color(red: 0.02, green: 0.25, blue: 0.22), Color(red: 0.05, green: 0.55, blue: 0.45), Color(red: 0.55, green: 0.90, blue: 0.60)]
    case 3: return [Color(red: 0.10, green: 0.10, blue: 0.12), Color(red: 0.25, green: 0.25, blue: 0.30), Color(red: 0.45, green: 0.45, blue: 0.52)]
    case 4: return [Color(red: 0.95, green: 0.45, blue: 0.25), Color(red: 0.95, green: 0.65, blue: 0.30), Color(red: 0.98, green: 0.85, blue: 0.45)]
    default: return [Color(red: 0.10, green: 0.35, blue: 0.85), Color(red: 0.25, green: 0.60, blue: 0.98), Color(red: 0.55, green: 0.85, blue: 1.0)]
    }
}

let nomsFonds = ["Océan", "Nuit violette", "Forêt", "Mono", "Coucher de soleil"]

func heureTexte(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.dateFormat = "HH:mm"
    return f.string(from: date)
}

func dateTexte(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.dateFormat = "EEEE d MMMM"
    return f.string(from: date).capitalized
}

func niveauBatterie() -> Int? {
    let niveau = UIDevice.current.batteryLevel
    guard niveau >= 0 else { return nil }
    return Int((niveau * 100).rounded())
}

// MARK: - Racine

enum Phase { case demarrage, configuration, verrouille, accueil }

struct ContentView: View {
    @State private var phase: Phase = .demarrage
    @State private var appOuverte: AppKind? = nil
    @State private var centreControle = false
    @AppStorage("fondIndex") private var fondIndex = 0
    @AppStorage("configurationTerminee") private var configurationTerminee = false
    @AppStorage("tweaksInstallesCSV") private var tweaksCSV = ""
    @State private var bougerFond = false

    private var tweaks: Set<String> { tweaksInstalles(tweaksCSV) }
    private var couleurs: [Color] {
        tweaks.contains("themeNeon")
            ? [Color(red: 0.05, green: 0.02, blue: 0.18), Color(red: 0.35, green: 0.05, blue: 0.55), Color(red: 0.05, green: 0.65, blue: 0.75)]
            : couleursFond(fondIndex)
    }
    private var ressort: Animation {
        tweaks.contains("rebond")
            ? .spring(response: 0.42, dampingFraction: 0.55)
            : .spring(response: 0.38, dampingFraction: 0.85)
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: couleurs, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .scaleEffect(tweaks.contains("fondFlou") ? 1.15 : 1.0)
                .blur(radius: tweaks.contains("fondFlou") ? 22 : 0)
                .animation(.easeInOut(duration: 0.6), value: tweaksCSV)

            if tweaks.contains("fondEtoile") {
                ForEach(0..<80, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(0.35 + Double(i % 5) * 0.13))
                        .frame(width: CGFloat(2 + (i % 3)), height: CGFloat(2 + (i % 3)))
                        .offset(x: CGFloat((i * 53) % 380) - 190,
                                y: CGFloat((i * 97) % 780) - 390)
                }
                .allowsHitTesting(false)
            }

            if tweaks.contains("pluieCoeurs") {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { contexte in
                    let t = contexte.date.timeIntervalSinceReferenceDate
                    ZStack {
                        ForEach(0..<18, id: \.self) { i in
                            Image(systemName: "heart.fill")
                                .font(.system(size: CGFloat(14 + (i % 4) * 7)))
                                .foregroundColor(Color.pink.opacity(0.55))
                                .offset(x: CGFloat((i * 67) % 360) - 180,
                                        y: CGFloat(-430 + (t * 45 + Double(i * 53)).truncatingRemainder(dividingBy: 920)))
                        }
                    }
                }
                .allowsHitTesting(false)
            }

            if tweaks.contains("modeNuitForce") {
                Color.black.opacity(0.38).ignoresSafeArea().allowsHitTesting(false)
            }

            if tweaks.contains("fondAnime") || tweaks.contains("themeNeon") {
                Circle().fill(Color.cyan.opacity(0.35)).frame(width: 320, height: 320)
                    .blur(radius: 70)
                    .offset(x: bougerFond ? 120 : -110, y: bougerFond ? -240 : -120)
                Circle().fill(Color.pink.opacity(0.32)).frame(width: 280, height: 280)
                    .blur(radius: 70)
                    .offset(x: bougerFond ? -130 : 120, y: bougerFond ? 260 : 140)
            }

            switch phase {
            case .demarrage:
                BootView()
                    .transition(.opacity)
            case .configuration:
                ConfigurationView {
                    configurationTerminee = true
                    SonsRobyOS.jouer(.deverrouillage)
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.88)) { phase = .verrouille }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.04)))
            case .verrouille:
                EcranVerrouille { withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) { phase = .accueil } }
                    .transition(.move(edge: .top).combined(with: .opacity))
            case .accueil:
                EcranAccueil(appOuverte: $appOuverte, centreControle: $centreControle)
                    .transition(.scale(scale: 1.07).combined(with: .opacity))
            }

            if let app = appOuverte, phase == .accueil {
                VueApp(app: app) {
                    withAnimation(ressort) { appOuverte = nil }
                }
                .transition(.scale(scale: 0.55, anchor: .center).combined(with: .opacity))
                .zIndex(2)
            }

            if phase == .accueil {
                VStack {
                    DynamicIsland().padding(.top, 2)
                    Spacer()
                }
                .zIndex(4)
            }

            if centreControle, phase == .accueil {
                CentreControle { withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { centreControle = false } }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(3)
            }
        }
        .onChange(of: configurationTerminee) { _, terminee in
            if !terminee && phase == .accueil {
                appOuverte = nil
                centreControle = false
                withAnimation(.easeInOut(duration: 0.4)) { phase = .configuration }
            }
        }
        .preferredColorScheme(tweaks.contains("modeNuitForce") ? .dark : nil)
        .onAppear {
            if fondIndex > 4 { fondIndex = 0 }
            UIDevice.current.isBatteryMonitoringEnabled = true
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) { bougerFond = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.7) {
                withAnimation(.easeInOut(duration: 0.45)) {
                    phase = configurationTerminee ? .verrouille : .configuration
                }
            }
        }
    }
}

struct DemarrageView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "iphone.gen3")
                .font(.system(size: 72, weight: .light))
                .foregroundColor(.white)
            Text("RobyOS")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("Style iOS 18")
                .font(.headline)
                .foregroundColor(.white.opacity(0.85))
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .padding(.top, 10)
        }
    }
}

// MARK: - Écran verrouillé

struct EcranVerrouille: View {
    var deverrouiller: () -> Void
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"
    @State private var glissement: CGFloat = 0
    @State private var torcheVerrouille = false

    private func basculerTorcheVerrouille() {
        torcheVerrouille.toggle()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        guard let appareil = AVCaptureDevice.default(for: .video), appareil.hasTorch else { return }
        do {
            try appareil.lockForConfiguration()
            appareil.torchMode = torcheVerrouille ? .on : .off
            appareil.unlockForConfiguration()
        } catch { }
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
                .padding(.top, 24)

            TimelineView(.periodic(from: Date(), by: 1)) { contexte in
                VStack(spacing: 2) {
                    Text(dateTexte(contexte.date))
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.white.opacity(0.95))
                    Text(heureTexte(contexte.date))
                        .font(.system(size: 76, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }

            Text("Bonjour \(nomAffiche)")
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))

            HStack(spacing: 14) {
                WidgetAnalogique(taille: 76)
                WidgetMeteoMini()
                    .frame(maxWidth: 220)
            }
            .padding(.top, 14)

            VStack(spacing: 10) {
                ForEach(Array(notificationsRobyOS.prefix(2))) { notif in
                    CarteNotification(notif: notif)
                }
            }
            .padding(.top, 12)

            Spacer()

            HStack {
                Button { basculerTorcheVerrouille() } label: {
                    Image(systemName: torcheVerrouille ? "flashlight.on.fill" : "flashlight.off.fill")
                        .font(.title3)
                        .foregroundColor(torcheVerrouille ? .black : .white)
                        .frame(width: 52, height: 52)
                        .background(torcheVerrouille ? Color.white : Color.black.opacity(0.35))
                        .clipShape(Circle())
                }
                Spacer()
                Button(action: deverrouiller) {
                    Image(systemName: "camera.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .frame(width: 52, height: 52)
                        .background(Color.black.opacity(0.35))
                        .clipShape(Circle())
                }
            }
            .padding(.bottom, 14)

            Button(action: deverrouiller) {
                VStack(spacing: 6) {
                    Image(systemName: "chevron.up")
                        .font(.title3.weight(.bold))
                    Text("Glisse ou touche pour ouvrir")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.22))
                .clipShape(Capsule())
            }
            .offset(y: glissement)
            .gesture(
                DragGesture()
                    .onChanged { valeur in glissement = min(0, valeur.translation.height) }
                    .onEnded { valeur in
                        if valeur.translation.height < -60 { deverrouiller() }
                        withAnimation(.spring()) { glissement = 0 }
                    }
            )

            Capsule()
                .fill(Color.white.opacity(0.9))
                .frame(width: 140, height: 5)
                .padding(.top, 14)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Accueil

struct EcranAccueil: View {
    @Binding var appOuverte: AppKind?
    @Binding var centreControle: Bool
    @AppStorage("tailleIcones") private var tailleIcones = 60.0
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"
    @AppStorage("tweaksInstallesCSV") private var tweaksCSV = ""
    @AppStorage("dopamineJailbreake") private var jailbreake = false
    @State private var page = 0
    @State private var modeEdition = false
    @State private var spotlight = false
    @State private var notifications = false
    @State private var multitache = false
    @State private var appInstalleeOuverte: AppInstallee? = nil
    @AppStorage("ipaInstalleesJSON") private var ipaJSON = ""
    @AppStorage("appsRecentesCSV") private var recentesCSV = ""

    private var installees: [AppInstallee] { appsInstallees(depuis: ipaJSON) }
    private var recentes: [AppKind] {
        recentesCSV.split(separator: ",").compactMap { AppKind(rawValue: String($0)) }
    }

    private var tweaks: Set<String> { tweaksInstalles(tweaksCSV) }
    private var taille: CGFloat {
        var t = min(CGFloat(tailleIcones), 60)
        if tweaks.contains("iconesGeantes") { t *= 1.12 }
        if tweaks.contains("iconesMini") { t *= 0.76 }
        if tweaks.contains("grille5") { t = min(t, 48) }
        return t
    }
    private var colonnes: Int { tweaks.contains("grille5") ? 5 : 4 }
    private var ressort: Animation {
        tweaks.contains("rebond")
            ? .spring(response: 0.42, dampingFraction: 0.55)
            : .spring(response: 0.38, dampingFraction: 0.85)
    }

    private let page1: [AppKind] = [.dopamine, .tweaks, .jeux, .notes,
                                    .calculatrice, .horloge, .meteo, .photos,
                                    .safari, .messages, .musique, .reglages]
    private let page2: [AppKind] = [.appstore, .installer, .sante, .cartes,
                                    .fichiers, .rappels, .calendrier, .camera,
                                    .mail, .contacts, .podcasts, .livres]
    private let page3: [AppKind] = [.bourse, .maison, .raccourcis, .traduire,
                                    .boussole, .telephone]
    private let dock: [AppKind] = [.telephone, .safari, .messages, .musique]

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 10) {
                // Place pour la Dynamic Island simulée (petite pilule sous l'encoche).
                // Pas de fausse barre de statut : la vraie barre iOS reste seule.
                Color.clear.frame(height: 30)

                TabView(selection: $page) {
                    pageAccueil(apps: page1, avecWidgets: true).tag(0)
                    pageAccueil(apps: page2, avecWidgets: false).tag(1)
                    pageAccueil(apps: page3, avecWidgets: false).tag(2)
                    pageBibliotheque.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.45, dampingFraction: 0.88), value: page)

                HStack(spacing: 7) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(page == i ? 1 : 0.45))
                            .frame(width: 7, height: 7)
                            .scaleEffect(page == i ? 1.25 : 1)
                            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: page)
                    }
                }

                HStack(spacing: 10) {
                    boutonPilule("Rechercher", "magnifyingglass") {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { spotlight = true }
                    }
                    boutonRond("switch.2") {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { centreControle = true }
                    }
                    boutonRond("bell.badge.fill") {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { notifications = true }
                    }
                    boutonRond("square.stack.3d.up.fill") {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { multitache = true }
                    }
                }

                // Dock normal façon iOS : 4 apps, hauteur contenue
                HStack(spacing: 18) {
                    ForEach(dock) { app in
                        BoutonApp(app: app, taille: min(taille, 56),
                                  montrerTitre: false, jiggle: modeEdition || tweaks.contains("jigglePermanent")) {
                            ouvrir(app)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background {
                    if tweaks.contains("dockArcEnCiel") {
                        LinearGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple],
                                       startPoint: .leading, endPoint: .trailing)
                            .opacity(0.75)
                    } else if tweaks.contains("dockTransparent") {
                        Color.clear
                    } else {
                        Color.white.opacity(0.28)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .shadow(color: tweaks.contains("dockFlottant") ? .black.opacity(0.35) : .clear, radius: 14, y: 6)
                .padding(.horizontal, tweaks.contains("dockFlottant") ? 44 : 16)
                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: tweaksCSV)
                .padding(.bottom, 6)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .overlay(alignment: .topTrailing) {
                if modeEdition {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { modeEdition = false }
                    } label: {
                        Text("OK")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 18).padding(.vertical, 6)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }
                    .padding(.top, 34)
                    .padding(.trailing, 20)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { valeur in
                    if valeur.translation.height > 70 {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { centreControle = true }
                    }
                }
        )
        .overlay {
            if spotlight {
                SpotlightView(ouvrir: { ouvrir($0) },
                              ouvrirInstallee: { app in
                                  spotlight = false
                                  withAnimation(ressort) { appInstalleeOuverte = app }
                              },
                              fermer: { withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { spotlight = false } })
                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
            }
            if notifications {
                CentreNotifications {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { notifications = false }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            if multitache {
                MultitacheView(recentes: recentes, ouvrir: { ouvrir($0) }) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { multitache = false }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
            if let app = appInstalleeOuverte {
                VueAppInstallee(app: app) {
                    withAnimation(ressort) { appInstalleeOuverte = nil }
                }
                .transition(.scale(scale: 0.55).combined(with: .opacity))
            }
        }
    }

    private func boutonRond(_ symbole: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbole)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(Color.white.opacity(0.22))
                .clipShape(Circle())
        }
    }

    private func boutonPilule(_ titre: String, _ symbole: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbole)
                if !titre.isEmpty { Text(titre) }
            }
            .font(.caption.weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.22))
            .clipShape(Capsule())
        }
    }

    @ViewBuilder
    private var pageBibliotheque: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Bibliothèque d'apps")
                    .font(.title2.weight(.bold)).foregroundColor(.white)
                if !installees.isEmpty {
                    Text("Installées via IPA Installer")
                        .font(.headline).foregroundColor(.white.opacity(0.9))
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 24) {
                        ForEach(installees) { app in
                            Button {
                                SonsRobyOS.jouer(.clic)
                                withAnimation(ressort) { appInstalleeOuverte = app }
                            } label: {
                                VStack(spacing: 5) {
                                    IconeInstallee(app: app, taille: taille)
                                    Text(app.nom).font(.caption.weight(.medium))
                                        .foregroundColor(.white).lineLimit(1)
                                        .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                                }
                            }
                            .buttonStyle(StyleAppuiElastique())
                        }
                    }
                }
                ForEach(Array([("Essentiel", [AppKind.telephone, .messages, .safari, .mail]),
                         ("Jeux et fun", [AppKind.jeux, .musique, .podcasts, .livres]),
                         ("Créativité", [AppKind.photos, .camera, .notes, .raccourcis]),
                         ("Quotidien", [AppKind.horloge, .meteo, .rappels, .calendrier]),
                         ("Outils", [AppKind.reglages, .fichiers, .installer, .calculatrice]),
                         ("Jailbreak simulé", [AppKind.dopamine, .tweaks, .appstore, .boussole]),
                         ("Plus", [AppKind.sante, .cartes, .contacts, .bourse, .maison, .traduire])].enumerated()), id: \.offset) { _, categorie in
                    Text(categorie.0).font(.headline).foregroundColor(.white.opacity(0.9))
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 24) {
                        ForEach(categorie.1) { app in
                            BoutonApp(app: app, taille: taille,
                                      montrerTitre: !tweaks.contains("sansLabels")) { ouvrir(app) }
                        }
                    }
                }
                Spacer(minLength: 30)
            }
            .padding(.horizontal, 22)
            .padding(.top, 4)
        }
    }

    private func ouvrir(_ app: AppKind) {
        if modeEdition {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { modeEdition = false }
            return
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        SonsRobyOS.jouer(.clic)
        var liste = recentes.filter { $0 != app }
        liste.insert(app, at: 0)
        recentesCSV = liste.prefix(6).map(\.rawValue).joined(separator: ",")
        spotlight = false
        multitache = false
        withAnimation(ressort) { appOuverte = app }
    }

    @ViewBuilder
    private func pageAccueil(apps: [AppKind], avecWidgets: Bool) -> some View {
        VStack(spacing: 20) {
            if avecWidgets {
                if tweaks.contains("horlogeGeante") {
                    TimelineView(.periodic(from: Date(), by: 1)) { contexte in
                        Text(heureTexte(contexte.date))
                            .font(.system(size: 74, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
                    }
                }
                // Widgets façon V1 : horloge + batterie côte à côte
                HStack(spacing: 12) {
                    WidgetHorloge()
                    WidgetBatterie(nom: nomAffiche)
                }
                .padding(.horizontal, 18)
            } else {
                HStack {
                    Text(jailbreake ? "Jailbreaké (simulé) ✓" : "Astuce : appui long sur une icône = mode édition")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.black.opacity(0.25))
                        .clipShape(Capsule())
                    Spacer()
                }
                .padding(.horizontal, 20)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: colonnes), spacing: 20) {
                ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                    BoutonApp(app: app, taille: taille,
                              montrerTitre: !tweaks.contains("sansLabels"),
                              jiggle: modeEdition || tweaks.contains("jigglePermanent"),
                              delaiJiggle: Double(index % 4) * 0.07) {
                        ouvrir(app)
                    }
                    .onLongPressGesture(minimumDuration: 0.45) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { modeEdition = true }
                    }
                }
            }
            .padding(.horizontal, 24)
            Spacer(minLength: 0)
        }
        .padding(.top, 6)
    }
}

struct WidgetHorloge: View {
    var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { contexte in
            VStack(alignment: .leading, spacing: 2) {
                Text(dateTexte(contexte.date))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(1)
                Text(heureTexte(contexte.date))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.black.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

struct WidgetBatterie: View {
    var nom: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("RobyOS de \(nom)")
                .font(.caption.weight(.semibold))
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(1)
            if let niveau = niveauBatterie() {
                Text("\(niveau) %")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Batterie réelle")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.85))
            } else {
                Text("— %")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Batterie inconnue")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.black.opacity(0.25))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

// MARK: - Icône d'app façon V1 (dessinée, aucune image) (image embarquée, repli dessiné si absente)

struct IconeAppV1: View {
    var app: AppKind
    var taille: CGFloat
    var rondes: Bool = false
    @AppStorage("tweaksInstallesCSV") private var tweaksCSV = ""

    private var tweaks: Set<String> { tweaksInstalles(tweaksCSV) }

    var body: some View {
        ZStack {
            shape
                .fill(LinearGradient(colors: app.couleurs, startPoint: .top, endPoint: .bottom))
                .frame(width: taille, height: taille)
                .shadow(color: tweaks.contains("ombresNeon") ? Color.cyan.opacity(0.9) : .black.opacity(0.25),
                        radius: tweaks.contains("ombresNeon") ? 10 : 4, y: 2)
            Image(systemName: app.symbole)
                .font(.system(size: taille * 0.44, weight: .semibold))
                .foregroundColor(app.symboleSombre ? Color(red: 0.25, green: 0.25, blue: 0.28) : .white)
        }
        .frame(width: taille, height: taille)
    }

    private var shape: AnyShape {
        if rondes { return AnyShape(Circle()) }
        if tweaks.contains("iconesCarrees") {
            return AnyShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        return AnyShape(RoundedRectangle(cornerRadius: taille * 0.24, style: .continuous))
    }
}

struct StyleAppuiElastique: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.86 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

struct BoutonApp: View {
    var app: AppKind
    var taille: CGFloat
    var montrerTitre: Bool = true
    var jiggle: Bool = false
    var delaiJiggle: Double = 0
    var action: () -> Void
    @AppStorage("tweaksInstallesCSV") private var tweaksCSV = ""
    @AppStorage("dopamineJailbreake") private var jailbreake = false
    @State private var angle: Double = 0
    @State private var apparue = false

    private var rondes: Bool { tweaksInstalles(tweaksCSV).contains("iconesRondes") }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack(alignment: .topTrailing) {
                    IconeAppV1(app: app, taille: taille, rondes: rondes)

                    if app == .tweaks && !jailbreake {
                        Image(systemName: "lock.fill")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.white)
                            .padding(5)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 6, y: -6)
                    }
                    if tweaksInstalles(tweaksCSV).contains("badgesPartout") {
                        Text("1")
                            .font(.caption2.weight(.heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.red)
                            .clipShape(Capsule())
                            .offset(x: 7, y: -7)
                    }
                    if app == .dopamine && jailbreake {
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.heavy))
                            .foregroundColor(.white)
                            .padding(5)
                            .background(Color.green)
                            .clipShape(Circle())
                            .offset(x: 6, y: -6)
                    }
                }
                if montrerTitre {
                    Text(app.titre)
                        .font(.caption.weight(tweaksInstalles(tweaksCSV).contains("labelsColores") ? .heavy : .medium))
                        .foregroundColor(tweaksInstalles(tweaksCSV).contains("labelsColores") ? .yellow : .white)
                        .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(StyleAppuiElastique())
        .rotationEffect(.degrees(angle + (tweaksInstalles(tweaksCSV).contains("iconesInclinees") ? -7 : 0)))
        .scaleEffect(apparue ? 1 : 0.6)
        .opacity(apparue ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.65).delay(delaiJiggle)) { apparue = true }
            majJiggle()
        }
        .onChange(of: jiggle) { _, _ in majJiggle() }
    }

    private func majJiggle() {
        if jiggle {
            angle = -2.2
            withAnimation(.easeInOut(duration: 0.14).repeatForever(autoreverses: true).delay(delaiJiggle)) {
                angle = 2.2
            }
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { angle = 0 }
        }
    }
}

// MARK: - Fenêtre d’app

struct VueApp: View {
    var app: AppKind
    var fermer: () -> Void

    private var fondSombre: Bool { app == .dopamine || app == .tweaks || app == .camera || app == .jeux }

    var body: some View {
        ZStack(alignment: .bottom) {
            (fondSombre ? Color.black : Color(.systemBackground)).ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text(app.titre)
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(fondSombre ? .white : .primary)
                    Spacer()
                    Button(action: fermer) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)

                contenu
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            Button(action: fermer) {
                Capsule()
                    .fill(Color.primary.opacity(0.85))
                    .frame(width: 150, height: 6)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Retour à l’accueil")
        }
    }

    @ViewBuilder
    private var contenu: some View {
        switch app {
        case .notes: NotesView()
        case .calculatrice: CalculatriceView()
        case .horloge: HorlogeView()
        case .meteo: MeteoView()
        case .photos: PhotosView()
        case .safari: SafariView()
        case .messages: MessagesView()
        case .reglages: ReglagesView()
        case .telephone: TelephoneView()
        case .dopamine: DopamineView()
        case .tweaks: TweaksView()
        case .musique: MusiqueView()
        case .appstore: AppStoreView()
        case .sante: SanteView()
        case .cartes: CartesView()
        case .fichiers: FichiersView()
        case .rappels: RappelsView()
        case .calendrier: CalendrierView()
        case .camera: CameraView()
        case .mail: MailView()
        case .installer: IPAInstallerView()
        case .jeux: JeuxView()
        case .contacts: ContactsView()
        case .podcasts: PodcastsView()
        case .livres: LivresView()
        case .bourse: BourseView()
        case .maison: MaisonView()
        case .raccourcis: RaccourcisView()
        case .traduire: TraduireView()
        case .boussole: BoussoleView()
        }
    }
}

// MARK: - Centre de contrôle

struct CentreControle: View {
    var fermer: () -> Void
    @State private var avion = false
    @State private var wifi = true
    @State private var bluetooth = true
    @State private var torche = false
    @State private var torcheSimulee = false
    @State private var luminosite = Double(UIScreen.main.brightness)

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
                .onTapGesture { fermer() }

            VStack(spacing: 16) {
                Text("Centre de contrôle")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 4), spacing: 14) {
                    Bascule(titre: "Avion", symbole: "airplane", actif: avion, couleur: .orange) { avion.toggle() }
                    Bascule(titre: "Wi-Fi", symbole: "wifi", actif: wifi && !avion, couleur: .blue) { wifi.toggle() }
                    Bascule(titre: "Bluetooth", symbole: "antenna.radiowaves.left.and.right", actif: bluetooth && !avion, couleur: .blue) { bluetooth.toggle() }
                    Bascule(titre: "Torche", symbole: "flashlight.on.fill", actif: torche, couleur: .yellow) { basculerTorche() }
                }
                .padding(.horizontal, 20)

                if torcheSimulee {
                    Text("Torche non disponible ici : bascule simulée dans RobyOS.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Text("Avion, Wi-Fi et Bluetooth sont simulés dans RobyOS uniquement.")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))

                VStack(alignment: .leading, spacing: 6) {
                    Label("Luminosité réelle", systemImage: "sun.max.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                    Slider(value: $luminosite, in: 0.05...1.0) { _ in
                        UIScreen.main.brightness = CGFloat(luminosite)
                    }
                    .onChange(of: luminosite) { _, nouvelle in
                        UIScreen.main.brightness = CGFloat(nouvelle)
                    }
                    .tint(.white)
                }
                .padding(16)
                .background(Color.white.opacity(0.20))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.horizontal, 20)

                Button("Fermer", action: fermer)
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 11)
                    .background(Color.white.opacity(0.25))
                    .clipShape(Capsule())

                Spacer()
            }
            .padding(.top, 10)
        }
        .onAppear { luminosite = Double(UIScreen.main.brightness) }
    }

    private func basculerTorche() {
        let nouvelEtat = !torche
        guard let appareil = AVCaptureDevice.default(for: .video), appareil.hasTorch else {
            torche = nouvelEtat
            torcheSimulee = true
            return
        }
        do {
            try appareil.lockForConfiguration()
            appareil.torchMode = nouvelEtat ? .on : .off
            appareil.unlockForConfiguration()
            torche = nouvelEtat
            torcheSimulee = false
        } catch {
            torche = nouvelEtat
            torcheSimulee = true
        }
    }
}

struct Bascule: View {
    var titre: String
    var symbole: String
    var actif: Bool
    var couleur: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbole)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(width: 54, height: 54)
                    .background(actif ? couleur : Color.white.opacity(0.30))
                    .clipShape(Circle())
                Text(titre)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}
