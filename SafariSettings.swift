import SwiftUI
import UIKit
import WebKit

// MARK: - Safari simplifié

struct SafariView: View {
    @State private var adresse = "https://www.apple.com/fr/"
    @State private var urlActuelle = URL(string: "https://www.apple.com/fr/")!
    @State private var rechargements = 0

    private let favoris: [(String, String)] = [
        ("Apple", "https://www.apple.com/fr/"),
        ("Wikipédia", "https://fr.wikipedia.org/"),
        ("GitHub", "https://github.com/robz1234-dev")
    ]

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                TextField("Adresse du site", text: $adresse)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .onSubmit(charger)
                Button(action: charger) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                }
                Button { rechargements += 1 } label: {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.title2)
                }
            }
            .padding(.horizontal, 16)

            HStack(spacing: 10) {
                ForEach(favoris.indices, id: \.self) { i in
                    Button(favoris[i].0) {
                        adresse = favoris[i].1
                        charger()
                    }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            VueWeb(url: urlActuelle, rechargements: rechargements)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 10)
                .padding(.bottom, 40)
        }
        .padding(.top, 4)
    }

    private func charger() {
        var texte = adresse.trimmingCharacters(in: .whitespacesAndNewlines)
        if !texte.hasPrefix("http://") && !texte.hasPrefix("https://") {
            texte = "https://" + texte
        }
        if let url = URL(string: texte) {
            urlActuelle = url
            adresse = texte
            rechargements += 1
        }
    }
}

struct VueWeb: UIViewRepresentable {
    var url: URL
    var rechargements: Int

    final class Coordinateur {
        var dernierRechargement = -1
    }

    func makeCoordinator() -> Coordinateur { Coordinateur() }

    func makeUIView(context: Context) -> WKWebView {
        let vue = WKWebView()
        vue.allowsBackForwardNavigationGestures = true
        vue.load(URLRequest(url: url))
        context.coordinator.dernierRechargement = rechargements
        return vue
    }

    func updateUIView(_ vue: WKWebView, context: Context) {
        if context.coordinator.dernierRechargement != rechargements {
            context.coordinator.dernierRechargement = rechargements
            vue.load(URLRequest(url: url))
        }
    }
}

// MARK: - Réglages RobyOS

struct ReglagesView: View {
    @AppStorage("fondIndex") private var fondIndex = 0
    @AppStorage("configurationTerminee") private var configurationTerminee = true
    @AppStorage("tailleIcones") private var tailleIcones = 60.0
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"

    var body: some View {
        Form {
            Section("Personnalisation") {
                HStack {
                    Text("Nom affiché")
                    Spacer()
                    TextField("Nom", text: $nomAffiche)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 140)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Fond d’écran")
                    HStack(spacing: 10) {
                        ForEach(nomsFonds.indices, id: \.self) { i in
                            Button { fondIndex = i } label: {
                                LinearGradient(colors: couleursFond(i), startPoint: .topLeading, endPoint: .bottomTrailing)
                                    .frame(width: 40, height: 66)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(fondIndex == i ? Color.blue : Color.clear, lineWidth: 3)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text(nomsFonds[min(max(fondIndex, 0), nomsFonds.count - 1)])
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Taille des icônes : \(Int(tailleIcones))")
                    Slider(value: $tailleIcones, in: 48...60, step: 2)
                }
                .padding(.vertical, 4)
            }

            Section("À propos") {
                LigneInfo(titre: "Nom", valeur: "RobyOS")
                LigneInfo(titre: "Style", valeur: "iOS 18")
                LigneInfo(titre: "Version", valeur: "4.0")
                LigneInfo(titre: "Apps", valeur: "30 (dont Jeux : 6 jeux)")
                LigneInfo(titre: "Tweaks", valeur: "23 (simulation)")
                LigneInfo(titre: "Appareil", valeur: UIDevice.current.model)
                LigneInfo(titre: "Système réel", valeur: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
                if let niveau = niveauBatterie() {
                    LigneInfo(titre: "Batterie réelle", valeur: "\(niveau) %")
                }
            }

            Section("Configuration") {
                Button {
                    configurationTerminee = false
                } label: {
                    Label("Refaire la configuration", systemImage: "sparkles")
                }
                Text("Relance l'assistant de premier démarrage (Bonjour, Wi-Fi, Face ID simulé, fond d'écran). Tes données RobyOS sont conservées.")
                    .font(.footnote).foregroundColor(.secondary)
            }

            Section {
                Text("RobyOS est une app de personnalisation qui tourne par-dessus ton vrai système. Ce n’est ni un système d’exploitation, ni une ROM : elle ne remplace pas iOS.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.bottom, 36)
    }
}

struct LigneInfo: View {
    var titre: String
    var valeur: String

    var body: some View {
        HStack {
            Text(titre)
            Spacer()
            Text(valeur)
                .foregroundColor(.secondary)
        }
    }
}
