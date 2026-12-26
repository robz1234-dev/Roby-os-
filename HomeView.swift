import SwiftUI
import UIKit
import AVFoundation

// MARK: - Modèle

enum AppKind: String, CaseIterable, Identifiable {
    case notes, calculatrice, horloge, meteo, photos, safari, messages, reglages, telephone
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
        }
    }

    var symboleSombre: Bool { self == .photos || self == .notes }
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

enum Phase { case demarrage, verrouille, accueil }

struct ContentView: View {
    @State private var phase: Phase = .demarrage
    @State private var appOuverte: AppKind? = nil
    @State private var centreControle = false
    @AppStorage("fondIndex") private var fondIndex = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: couleursFond(fondIndex), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            switch phase {
            case .demarrage:
                DemarrageView()
                    .transition(.opacity)
            case .verrouille:
                EcranVerrouille { withAnimation(.easeInOut(duration: 0.35)) { phase = .accueil } }
                    .transition(.move(edge: .top).combined(with: .opacity))
            case .accueil:
                EcranAccueil(appOuverte: $appOuverte, centreControle: $centreControle)
                    .transition(.opacity)
            }

            if let app = appOuverte, phase == .accueil {
                VueApp(app: app) {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.85)) { appOuverte = nil }
                }
                .transition(.scale(scale: 0.82).combined(with: .opacity))
                .zIndex(2)
            }

            if centreControle, phase == .accueil {
                CentreControle { withAnimation(.easeInOut(duration: 0.25)) { centreControle = false } }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(3)
            }
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation(.easeInOut(duration: 0.4)) { phase = .verrouille }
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
                        .font(.system(size: 84, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }

            Text("Bonjour \(nomAffiche)")
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))

            Spacer()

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

// MARK: - Barre de statut

struct BarreStatut: View {
    var sombre: Bool = false
    var ouvrirCentre: (() -> Void)? = nil

    var body: some View {
        HStack {
            TimelineView(.periodic(from: Date(), by: 10)) { contexte in
                Text(heureTexte(contexte.date))
                    .font(.subheadline.weight(.semibold))
            }
            Spacer()
            Image(systemName: "cellularbars")
                .font(.caption.weight(.semibold))
            Image(systemName: "wifi")
                .font(.caption.weight(.semibold))
            if let niveau = niveauBatterie() {
                Text("\(niveau) %")
                    .font(.caption.weight(.semibold))
            }
            Image(systemName: "battery.100")
                .font(.caption)
        }
        .foregroundColor(sombre ? .black : .white)
        .padding(.horizontal, 26)
        .padding(.top, 8)
        .contentShape(Rectangle())
        .onTapGesture { ouvrirCentre?() }
    }
}

// MARK: - Accueil

struct EcranAccueil: View {
    @Binding var appOuverte: AppKind?
    @Binding var centreControle: Bool
    @AppStorage("tailleIcones") private var tailleIcones = 60.0
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"

    private let grille: [AppKind] = [.notes, .calculatrice, .horloge, .meteo, .photos, .safari, .messages, .reglages]
    private let dock: [AppKind] = [.telephone, .safari, .messages, .notes]

    var body: some View {
        VStack(spacing: 14) {
            BarreStatut { withAnimation(.easeInOut(duration: 0.25)) { centreControle = true } }

            HStack(spacing: 12) {
                WidgetHorloge()
                WidgetBatterie(nom: nomAffiche)
            }
            .padding(.horizontal, 18)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 22) {
                ForEach(grille) { app in
                    BoutonApp(app: app, taille: CGFloat(tailleIcones)) {
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.85)) { appOuverte = app }
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 6)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.25)) { centreControle = true }
            } label: {
                Label("Centre de contrôle", systemImage: "switch.2")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Color.white.opacity(0.22))
                    .clipShape(Capsule())
            }

            HStack(spacing: 22) {
                ForEach(dock) { app in
                    BoutonApp(app: app, taille: CGFloat(tailleIcones), montrerTitre: false) {
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.85)) { appOuverte = app }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.28))
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .padding(.horizontal, 16)

            Capsule()
                .fill(Color.white.opacity(0.9))
                .frame(width: 140, height: 5)
                .padding(.bottom, 8)
        }
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { valeur in
                    if valeur.translation.height > 70 {
                        withAnimation(.easeInOut(duration: 0.25)) { centreControle = true }
                    }
                }
        )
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

struct BoutonApp: View {
    var app: AppKind
    var taille: CGFloat
    var montrerTitre: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    RoundedRectangle(cornerRadius: taille * 0.24, style: .continuous)
                        .fill(LinearGradient(colors: app.couleurs, startPoint: .top, endPoint: .bottom))
                        .frame(width: taille, height: taille)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    Image(systemName: app.symbole)
                        .font(.system(size: taille * 0.44, weight: .semibold))
                        .foregroundColor(app.symboleSombre ? Color(red: 0.25, green: 0.25, blue: 0.28) : .white)
                }
                if montrerTitre {
                    Text(app.titre)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Fenêtre d’app

struct VueApp: View {
    var app: AppKind
    var fermer: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 0) {
                BarreStatut(sombre: true)
                HStack {
                    Text(app.titre)
                        .font(.largeTitle.weight(.bold))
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
                BarreStatut()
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
