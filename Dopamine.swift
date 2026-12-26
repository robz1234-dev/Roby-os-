import SwiftUI
import UIKit

// MARK: - Dopamine SIMULÉ (dans RobyOS uniquement)
//
// Important : ceci est une simulation visuelle à l'intérieur de RobyOS.
// Aucun exploit, aucun vrai jailbreak : l'iPhone et son vrai iOS ne sont
// ni modifiés ni jailbreakés. Les « tweaks » ne changent que RobyOS.

struct BadgeSimulation: View {
    var body: some View {
        Text("SIMULATION")
            .font(.caption2.weight(.heavy))
            .foregroundColor(.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.yellow)
            .clipShape(Capsule())
    }
}

/// Logo goutte original dessiné en SwiftUI (inspiré, pas une copie).
struct LogoGoutte: View {
    var taille: CGFloat = 110
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.10, blue: 0.14),
                                              Color(red: 0.22, green: 0.22, blue: 0.30)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: taille, height: taille)
                .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1))
            GoutteForme()
                .fill(LinearGradient(colors: [Color(red: 0.45, green: 0.85, blue: 1.0),
                                              Color(red: 0.15, green: 0.45, blue: 1.0),
                                              Color(red: 0.55, green: 0.30, blue: 0.95)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: taille * 0.46, height: taille * 0.62)
                .shadow(color: .blue.opacity(0.6), radius: 10, y: 4)
            Circle()
                .fill(Color.white.opacity(0.85))
                .frame(width: taille * 0.10, height: taille * 0.10)
                .offset(x: -taille * 0.10, y: taille * 0.10)
        }
        .scaleEffect(pulse ? 1.04 : 0.98)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

struct GoutteForme: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + h * 0.68),
                   control1: CGPoint(x: rect.midX + w * 0.10, y: rect.minY + h * 0.30),
                   control2: CGPoint(x: rect.maxX, y: rect.minY + h * 0.45))
        p.addArc(center: CGPoint(x: rect.midX, y: rect.minY + h * 0.68),
                 radius: w / 2, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                   control1: CGPoint(x: rect.minX, y: rect.minY + h * 0.45),
                   control2: CGPoint(x: rect.midX - w * 0.10, y: rect.minY + h * 0.30))
        p.closeSubpath()
        return p
    }
}

enum EtapeDopamine { case pret, enCours, respring, jailbreake }

struct DopamineView: View {
    @AppStorage("dopamineJailbreake") private var jailbreake = false
    @AppStorage("dopamineTweaksActifs") private var tweaksActifs = true
    @State private var etape: EtapeDopamine = .pret
    @State private var logs: [String] = []
    @State private var progression: Double = 0
    @State private var montrerReglages = false
    @State private var tache: Task<Void, Never>? = nil

    private let lignesLog = [
        "[RobyOS] Démarrage de la simulation…",
        "[RobyOS] Vérification de l’environnement RobyOS : OK",
        "[RobyOS] Chargement du thème iOS 18…",
        "[RobyOS] Préparation du magasin de tweaks…",
        "[RobyOS] Application des animations spring…",
        "[RobyOS] Activation des icônes personnalisées…",
        "[RobyOS] Tout est prêt, respring simulé…"
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.04, green: 0.04, blue: 0.07),
                                    Color(red: 0.10, green: 0.08, blue: 0.18)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            if etape == .respring {
                VStack(spacing: 20) {
                    LogoGoutte(taille: 130)
                    Text("Respring…")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.9))
                    ProgressView().tint(.white)
                }
                .transition(.opacity)
            } else {
                ScrollView {
                    VStack(spacing: 18) {
                        HStack {
                            BadgeSimulation()
                            Spacer()
                            Button { montrerReglages.toggle() } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.title3)
                                    .foregroundColor(.white.opacity(0.85))
                            }
                        }

                        LogoGoutte(taille: 120)
                            .padding(.top, 6)

                        VStack(spacing: 3) {
                            Text("Dopamine")
                                .font(.system(size: 38, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("Version RobyOS 2.0 — simulation")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.65))
                            Text("iPhone 11 • RobyOS style iOS 18")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }

                        if montrerReglages {
                            VStack(spacing: 12) {
                                Toggle("Activer les tweaks RobyOS", isOn: $tweaksActifs)
                                Toggle("État jailbreaké (simulé)", isOn: $jailbreake)
                                    .onChange(of: jailbreake) { _, v in
                                        etape = v ? .jailbreake : .pret
                                    }
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .tint(.blue)
                            .padding(16)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        if etape == .enCours {
                            VStack(alignment: .leading, spacing: 10) {
                                ProgressView(value: progression)
                                    .tint(.cyan)
                                ForEach(Array(logs.enumerated()), id: \.offset) { _, ligne in
                                    Text(ligne)
                                        .font(.system(.caption, design: .monospaced))
                                        .foregroundColor(.green.opacity(0.9))
                                        .transition(.opacity)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(Color.black.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        Button(action: boutonPrincipal) {
                            Text(texteBouton)
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(etape == .jailbreake ? Color.green : Color.blue)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .disabled(etape == .enCours)
                        .opacity(etape == .enCours ? 0.6 : 1)

                        if etape == .jailbreake {
                            Label("Jailbreaké (dans RobyOS) — ouvre l’app Tweaks sur l’accueil !",
                                  systemImage: "checkmark.seal.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.green)
                                .multilineTextAlignment(.center)
                                .transition(.scale.combined(with: .opacity))
                        }

                        Text("Simulation uniquement : aucun vrai jailbreak, ton iPhone et son vrai iOS ne sont pas modifiés. Les tweaks ne changent que l’apparence de RobyOS.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 48)
                    }
                    .padding(20)
                }
            }
        }
        .onAppear { etape = jailbreake ? .jailbreake : .pret }
        .onDisappear { tache?.cancel() }
    }

    private var texteBouton: String {
        switch etape {
        case .pret: return "Jailbreak"
        case .enCours: return "Jailbreak en cours…"
        case .respring: return "Respring…"
        case .jailbreake: return "Re-jailbreak (simulation)"
        }
    }

    private func boutonPrincipal() {
        guard etape != .enCours else { return }
        tache?.cancel()
        logs = []
        progression = 0
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { etape = .enCours }
        tache = Task { @MainActor in
            for (i, ligne) in lignesLog.enumerated() {
                try? await Task.sleep(nanoseconds: 420_000_000)
                if Task.isCancelled { return }
                withAnimation(.easeOut(duration: 0.25)) {
                    logs.append(ligne)
                    progression = Double(i + 1) / Double(lignesLog.count)
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            try? await Task.sleep(nanoseconds: 500_000_000)
            if Task.isCancelled { return }
            withAnimation(.easeInOut(duration: 0.35)) { etape = .respring }
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            if Task.isCancelled { return }
            jailbreake = true
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { etape = .jailbreake }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}

// MARK: - Tweaks (magasin façon Sileo, simulation)

struct Tweak: Identifiable {
    let id: String
    let nom: String
    let description: String
    let symbole: String
    let couleurs: [Color]
    let categorie: String
}

let catalogueTweaks: [Tweak] = [
    Tweak(id: "themeNeon", nom: "Néon Nuit", description: "Fond d’accueil néon violet/cyan qui brille.",
          symbole: "sparkles", couleurs: [.purple, .cyan], categorie: "Thèmes"),
    Tweak(id: "iconesRondes", nom: "Icônes Rondes", description: "Icônes d’accueil en cercles, comme un thème jailbreak.",
          symbole: "circle.grid.3x3.fill", couleurs: [.pink, .orange], categorie: "Icônes"),
    Tweak(id: "dockTransparent", nom: "Dock Invisible", description: "Le fond du Dock devient transparent.",
          symbole: "dock.rectangle", couleurs: [.gray, .black], categorie: "Dock"),
    Tweak(id: "dockFlottant", nom: "Dock Flottant", description: "Dock plus petit, détaché des bords, ombre portée.",
          symbole: "rectangle.on.rectangle", couleurs: [.blue, .indigo], categorie: "Dock"),
    Tweak(id: "rebond", nom: "Animations Rebond", description: "Ouverture d’apps en spring très rebondissant.",
          symbole: "arrow.up.bounce.right", couleurs: [.green, .mint], categorie: "Animations"),
    Tweak(id: "fondAnime", nom: "Fond Vivant", description: "Boules de lumière animées derrière les icônes.",
          symbole: "wand.and.stars", couleurs: [.orange, .pink], categorie: "Animations"),
    Tweak(id: "sansLabels", nom: "Sans Noms", description: "Cache les noms sous les icônes, accueil épuré.",
          symbole: "textformat.slash", couleurs: [.teal, .green], categorie: "Icônes"),
    Tweak(id: "iconesGeantes", nom: "Icônes Géantes", description: "Icônes d’accueil beaucoup plus grandes.",
          symbole: "square.grid.2x2.fill", couleurs: [.red, .orange], categorie: "Icônes"),
    Tweak(id: "barreNeon", nom: "Barre Néon", description: "Heure et batterie en cyan néon dans la barre de statut.",
          symbole: "antenna.radiowaves.left.and.right", couleurs: [.cyan, .blue], categorie: "Thèmes"),
    Tweak(id: "jigglePermanent", nom: "Jiggle Party", description: "Les icônes dansent tout le temps, comme en mode édition.",
          symbole: "music.note", couleurs: [.yellow, .orange], categorie: "Animations")
]

/// Ensemble des tweaks installés, persisté en CSV dans UserDefaults.
func tweaksInstalles(_ csv: String) -> Set<String> {
    Set(csv.split(separator: ",").map(String.init).filter { !$0.isEmpty })
}

struct TweaksView: View {
    @AppStorage("dopamineJailbreake") private var jailbreake = false
    @AppStorage("tweaksInstallesCSV") private var csv = ""
    @State private var recherche = ""
    @State private var enInstallation: String? = nil

    private var installes: Set<String> { tweaksInstalles(csv) }

    private var filtres: [Tweak] {
        catalogueTweaks.filter {
            recherche.isEmpty || $0.nom.localizedCaseInsensitiveContains(recherche)
                || $0.categorie.localizedCaseInsensitiveContains(recherche)
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.05, green: 0.05, blue: 0.09),
                                    Color(red: 0.12, green: 0.07, blue: 0.20)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            if !jailbreake {
                VStack(spacing: 16) {
                    BadgeSimulation()
                    Image(systemName: "lock.fill")
                        .font(.system(size: 52))
                        .foregroundColor(.white.opacity(0.85))
                    Text("Magasin verrouillé")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                    Text("Lance d’abord le « Jailbreak » simulé dans l’app Dopamine pour débloquer les tweaks RobyOS.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Tweaks")
                                    .font(.largeTitle.weight(.bold))
                                    .foregroundColor(.white)
                                Text("\(installes.count) installé\(installes.count > 1 ? "s" : "") • effet immédiat sur l’accueil")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.65))
                            }
                            Spacer()
                            BadgeSimulation()
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundColor(.white.opacity(0.6))
                            TextField("Rechercher un tweak", text: $recherche)
                                .foregroundColor(.white)
                                .autocorrectionDisabled(true)
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        ForEach(filtres) { tweak in
                            ligneTweak(tweak)
                        }

                        Text("Magasin simulé façon Sileo : les tweaks ne modifient que RobyOS, jamais ton vrai iOS.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.55))
                            .padding(.bottom, 48)
                    }
                    .padding(20)
                }
            }
        }
    }

    private func ligneTweak(_ tweak: Tweak) -> some View {
        let installe = installes.contains(tweak.id)
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: tweak.couleurs, startPoint: .top, endPoint: .bottom))
                    .frame(width: 54, height: 54)
                Image(systemName: tweak.symbole)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(tweak.nom)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(tweak.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
                Text(tweak.categorie.uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.cyan.opacity(0.9))
            }
            Spacer()
            Button { basculer(tweak) } label: {
                if enInstallation == tweak.id {
                    ProgressView().tint(.white)
                        .frame(width: 86, height: 34)
                } else {
                    Text(installe ? "Retirer" : "Installer")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(installe ? .red : .white)
                        .frame(width: 86, height: 34)
                        .background(installe ? Color.white.opacity(0.12) : Color.blue)
                        .clipShape(Capsule())
                }
            }
            .buttonStyle(.plain)
            .disabled(enInstallation != nil)
        }
        .padding(14)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func basculer(_ tweak: Tweak) {
        enInstallation = tweak.id
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            var ensemble = installes
            if ensemble.contains(tweak.id) { ensemble.remove(tweak.id) }
            else { ensemble.insert(tweak.id) }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                csv = ensemble.sorted().joined(separator: ",")
            }
            enInstallation = nil
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
