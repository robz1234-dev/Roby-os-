import SwiftUI
import UIKit

// MARK: - 8 nouvelles mini-apps RobyOS 4.0 (données locales, aucune API externe)

// MARK: Contacts

struct ContactRoby: Codable, Identifiable, Equatable {
    var id = UUID()
    var nom: String
    var telephone: String
}

struct ContactsView: View {
    @AppStorage("contactsJSON") private var json = ""
    @AppStorage("contactsInitialises") private var initialises = false
    @State private var recherche = ""
    @State private var nouveauNom = ""
    @State private var nouveauTel = ""
    @State private var message: String? = nil

    private var contacts: [ContactRoby] {
        (try? JSONDecoder().decode([ContactRoby].self, from: Data(json.utf8))) ?? []
    }
    private var filtres: [ContactRoby] {
        contacts.filter { recherche.isEmpty || $0.nom.localizedCaseInsensitiveContains(recherche) }
            .sorted { $0.nom.localizedCaseInsensitiveCompare($1.nom) == .orderedAscending }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                TextField("Rechercher un contact", text: $recherche)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled(true)
                HStack(spacing: 8) {
                    TextField("Nom", text: $nouveauNom).textFieldStyle(.roundedBorder)
                    TextField("Téléphone", text: $nouveauTel)
                        .textFieldStyle(.roundedBorder).keyboardType(.phonePad)
                    Button("Ajouter") { ajouter() }
                        .font(.subheadline.weight(.bold))
                        .disabled(nouveauNom.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if let message {
                    Text(message).font(.caption.weight(.semibold)).foregroundColor(.green)
                }
            }
            .padding(16)

            List {
                ForEach(filtres) { contact in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(LinearGradient(colors: [.gray, .indigo],
                                                         startPoint: .top, endPoint: .bottom))
                                .frame(width: 46, height: 46)
                            Text(String(contact.nom.prefix(1)).uppercased())
                                .font(.headline).foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(contact.nom).font(.headline)
                            Text(contact.telephone.isEmpty ? "Sans numéro" : contact.telephone)
                                .font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            message = "Appel simulé vers \(contact.nom) dans RobyOS."
                            SonsRobyOS.jouer(.clic)
                        } label: {
                            Image(systemName: "phone.fill").foregroundColor(.green)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .onDelete { indexSet in
                    var liste = contacts
                    let aSupprimer = indexSet.map { filtres[$0].id }
                    liste.removeAll { aSupprimer.contains($0.id) }
                    sauvegarder(liste)
                }
            }
            .listStyle(.plain)
        }
        .padding(.bottom, 36)
        .onAppear {
            if !initialises {
                initialises = true
                sauvegarder([
                    ContactRoby(nom: "Roby", telephone: "06 00 00 00 00"),
                    ContactRoby(nom: "Muse", telephone: "Dans cette app"),
                    ContactRoby(nom: "Dolphy", telephone: "Repo GitHub")
                ])
            }
        }
    }

    private func sauvegarder(_ liste: [ContactRoby]) {
        if let donnees = try? JSONEncoder().encode(liste) {
            json = String(data: donnees, encoding: .utf8) ?? ""
        }
    }
    private func ajouter() {
        let nom = nouveauNom.trimmingCharacters(in: .whitespaces)
        guard !nom.isEmpty else { return }
        sauvegarder(contacts + [ContactRoby(nom: nom, telephone: nouveauTel.trimmingCharacters(in: .whitespaces))])
        nouveauNom = ""
        nouveauTel = ""
        message = "\(nom) ajouté à tes contacts RobyOS."
        SonsRobyOS.jouer(.succes)
    }
}

// MARK: Podcasts

struct EpisodePodcast: Identifiable {
    var id: String { titre }
    var titre: String
    var emission: String
    var dureeMinutes: Int
    var symbole: String
}

struct PodcastsView: View {
    private let episodes: [EpisodePodcast] = [
        EpisodePodcast(titre: "RobyOS 4.0 : le retour des icônes V1", emission: "Le Podcast de Roby", dureeMinutes: 12, symbole: "iphone"),
        EpisodePodcast(titre: "Comment signer un IPA avec SideStore", emission: "Tech Facile", dureeMinutes: 9, symbole: "signature"),
        EpisodePodcast(titre: "Snake, Morpion et Memory : les jeux RobyOS", emission: "Gaming Pocket", dureeMinutes: 15, symbole: "gamecontroller.fill"),
        EpisodePodcast(titre: "Dolphy, la boîte à outils iPhone", emission: "Le Podcast de Roby", dureeMinutes: 11, symbole: "fish.fill"),
        EpisodePodcast(titre: "Néon, tweaks et fonds étoilés", emission: "Design Mobile", dureeMinutes: 8, symbole: "sparkles"),
        EpisodePodcast(titre: "Neon Drift : course de nuit", emission: "Gaming Pocket", dureeMinutes: 10, symbole: "car.fill")
    ]
    @State private var enLecture: String? = nil
    @State private var progression: Double = 0
    @State private var queFavoris = false
    @AppStorage("podcastsFavorisCSV") private var favorisCSV = ""
    private let minuteur = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var favoris: Set<String> { tweaksInstalles(favorisCSV) }
    private var affiches: [EpisodePodcast] {
        queFavoris ? episodes.filter { favoris.contains($0.titre) } : episodes
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Toggle("Favoris uniquement", isOn: $queFavoris)
                    .font(.subheadline.weight(.semibold))
                Text("Lecture simulée dans RobyOS : la barre avance, aucun vrai audio.")
                    .font(.caption).foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(affiches) { episode in
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(LinearGradient(colors: [.purple, .indigo], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 54, height: 54)
                                Image(systemName: episode.symbole).foregroundColor(.white).font(.title3)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(episode.titre).font(.headline).lineLimit(2)
                                Text("\(episode.emission) · \(episode.dureeMinutes) min")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button { basculerFavori(episode.titre) } label: {
                                Image(systemName: favoris.contains(episode.titre) ? "star.fill" : "star")
                                    .foregroundColor(.orange)
                            }
                            .buttonStyle(.plain)
                            Button { basculerLecture(episode) } label: {
                                Image(systemName: enLecture == episode.titre ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 36)).foregroundColor(.purple)
                            }
                            .buttonStyle(.plain)
                        }
                        if enLecture == episode.titre {
                            ProgressView(value: progression).tint(.purple)
                            Text("Lecture simulée… \(Int(progression * 100)) %")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                if affiches.isEmpty {
                    Text("Aucun favori pour l’instant. Touche l’étoile d’un épisode !")
                        .font(.subheadline).foregroundColor(.secondary)
                }
            }
            .padding(18)
            .padding(.bottom, 44)
        }
        .onReceive(minuteur) { _ in
            guard enLecture != nil else { return }
            progression += 1.0 / 60.0
            if progression >= 1 {
                progression = 0
                enLecture = nil
                SonsRobyOS.jouer(.succes)
            }
        }
    }

    private func basculerLecture(_ episode: EpisodePodcast) {
        if enLecture == episode.titre {
            enLecture = nil
        } else {
            enLecture = episode.titre
            progression = 0
            SonsRobyOS.jouer(.clic)
        }
    }
    private func basculerFavori(_ titre: String) {
        var ensemble = favoris
        if ensemble.contains(titre) { ensemble.remove(titre) } else { ensemble.insert(titre) }
        favorisCSV = ensemble.sorted().joined(separator: ",")
    }
}

// MARK: Livres

struct LivreRoby: Identifiable {
    var id: String { titre }
    var titre: String
    var auteur: String
    var symbole: String
    var couleurs: [Color]
    var pages: [String]
}

struct LivresView: View {
    private let livres: [LivreRoby] = [
        LivreRoby(titre: "Le Dauphin de Poche", auteur: "Roby", symbole: "fish.fill",
                  couleurs: [.blue, .cyan],
                  pages: [
                      "Il était une fois un petit dauphin qui vivait dans un iPhone. Chaque matin, il vérifiait le Wi-Fi, la batterie et les outils du bord.",
                      "Un jour, le dauphin trouva une porte secrète : elle menait à RobyOS, un monde où les icônes dansaient et où les tweaks brillaient comme des étoiles.",
                      "« Je peux tout faire ici ! » dit le dauphin. Il joua à Snake, gagna au Morpion, puis installa un fond étoilé pour la nuit.",
                      "Le soir, Roby éteignit l’écran. Le dauphin sourit : demain, une nouvelle version l’attendait. Fin."
                  ]),
        LivreRoby(titre: "Course Néon", auteur: "Studio RobyOS", symbole: "car.fill",
                  couleurs: [.pink, .purple],
                  pages: [
                      "La nuit tombait sur la ville néon. La voiture de Roby ronronnait, prête pour la course la plus rapide de RobyOS.",
                      "Au premier virage, les garlandes de Noël scintillaient. Roby attrapa trois cadeaux sans ralentir.",
                      "Le dernier tour fut serré : un drift parfait, des étincelles partout, et la ligne d’arrivée en vue.",
                      "Victoire ! Le garage débloqua une peinture arc-en-ciel. Roby leva les bras : champion de Neon Drift."
                  ]),
        LivreRoby(titre: "Le Train des Rails", auteur: "Roby", symbole: "tram.fill",
                  couleurs: [.orange, .red],
                  pages: [
                      "Le petit coureur sauta sur les rails du pôle Nord. Derrière lui, le gardien déguisé en Père Noël soufflait comme un train.",
                      "Il glissa sous une barrière, sauta sur un wagon et ramassa une rangée de pièces dorées.",
                      "Un aimant géant attira toutes les pièces. Le score grimpa, grimpa, jusqu’au record de la session.",
                      "Essoufflé mais heureux, le coureur s’assit sur le toit du train pour regarder les aurores. Fin du niveau."
                  ]),
        LivreRoby(titre: "Guide RobyOS 4.0", auteur: "Muse", symbole: "book.fill",
                  couleurs: [.green, .teal],
                  pages: [
                      "Bienvenue dans RobyOS 4.0 ! Cette version revient aux icônes dessinées de la V1 : un dégradé, un symbole, zéro image qui peut disparaître.",
                      "Tu as 30 apps, dont une app Jeux avec 6 jeux jouables et des records sauvegardés.",
                      "Après le jailbreak simulé Dopamine, 23 tweaks changent vraiment l’accueil : grille 5 colonnes, Dock arc-en-ciel, pluie de cœurs…",
                      "Rappel honnête : RobyOS est une app par-dessus ton vrai iOS. Pour installer de vrais IPA, c’est SideStore. Bonne lecture !"
                  ])
    ]
    @State private var livreChoisi: LivreRoby? = nil
    @AppStorage("livresPagesJSON") private var pagesJSON = ""

    private var pagesLues: [String: Int] {
        (try? JSONDecoder().decode([String: Int].self, from: Data(pagesJSON.utf8))) ?? [:]
    }

    var body: some View {
        Group {
            if let livre = livreChoisi {
                vueLecture(livre)
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(livres) { livre in
                            Button { livreChoisi = livre } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(LinearGradient(colors: livre.couleurs, startPoint: .top, endPoint: .bottom))
                                            .frame(width: 58, height: 78)
                                        Image(systemName: livre.symbole).foregroundColor(.white).font(.title2)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(livre.titre).font(.headline).foregroundColor(.primary)
                                        Text("par \(livre.auteur) · \(livre.pages.count) pages")
                                            .font(.caption).foregroundColor(.secondary)
                                        let page = pagesLues[livre.titre] ?? 0
                                        ProgressView(value: Double(page + 1), total: Double(livre.pages.count))
                                            .tint(.orange)
                                        Text(page >= livre.pages.count - 1 ? "Terminé ✓" : "Page \(page + 1) sur \(livre.pages.count)")
                                            .font(.caption2).foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(.secondary)
                                }
                                .padding(14)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(18)
                    .padding(.bottom, 44)
                }
            }
        }
    }

    private func vueLecture(_ livre: LivreRoby) -> some View {
        let page = min(max(pagesLues[livre.titre] ?? 0, 0), livre.pages.count - 1)
        return VStack(spacing: 18) {
            HStack {
                Button { livreChoisi = nil } label: {
                    Label("Livres", systemImage: "chevron.left").font(.headline)
                }
                Spacer()
                Text("Page \(page + 1)/\(livre.pages.count)")
                    .font(.subheadline.weight(.semibold)).foregroundColor(.secondary)
            }
            Text(livre.titre).font(.title2.weight(.bold))
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                Text(livre.pages[page])
                    .font(.title3)
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color(red: 0.99, green: 0.96, blue: 0.88))
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            HStack(spacing: 14) {
                Button("Précédent") { changerPage(livre, page - 1) }
                    .disabled(page == 0)
                Spacer()
                Button(page >= livre.pages.count - 1 ? "Terminé ✓" : "Suivant") {
                    changerPage(livre, page + 1)
                }
                .disabled(page >= livre.pages.count - 1)
            }
            .font(.headline)
            Spacer(minLength: 30)
        }
        .padding(18)
    }

    private func changerPage(_ livre: LivreRoby, _ page: Int) {
        var dict = pagesLues
        dict[livre.titre] = min(max(page, 0), livre.pages.count - 1)
        if let donnees = try? JSONEncoder().encode(dict) {
            pagesJSON = String(data: donnees, encoding: .utf8) ?? ""
        }
        SonsRobyOS.jouer(.clic)
    }
}

// MARK: Bourse (argent virtuel)

struct ActionBourse: Identifiable {
    var id: String { symbole }
    var symbole: String
    var nom: String
    var prixBase: Double
}

struct BourseView: View {
    private let actions: [ActionBourse] = [
        ActionBourse(symbole: "ROBY", nom: "RobyOS", prixBase: 42),
        ActionBourse(symbole: "DLPH", nom: "Dolphy", prixBase: 18),
        ActionBourse(symbole: "NEON", nom: "Neon Drift", prixBase: 27),
        ActionBourse(symbole: "SUBW", nom: "Subway Runner", prixBase: 13),
        ActionBourse(symbole: "TWEK", nom: "Tweaks & Co", prixBase: 9)
    ]
    @State private var prix: [String: Double] = [:]
    @AppStorage("bourseArgent") private var argent = 1000.0
    @AppStorage("boursePortefeuilleJSON") private var portefeuilleJSON = ""

    private var portefeuille: [String: Int] {
        (try? JSONDecoder().decode([String: Int].self, from: Data(portefeuilleJSON.utf8))) ?? [:]
    }
    private func prixDe(_ action: ActionBourse) -> Double { prix[action.symbole] ?? action.prixBase }
    private var valeurTotale: Double {
        argent + actions.reduce(0) { $0 + Double(portefeuille[$1.symbole] ?? 0) * prixDe($1) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 4) {
                    Text("Argent virtuel : \(argent, specifier: "%.2f") €")
                        .font(.title3.weight(.bold))
                    Text("Valeur totale du portefeuille : \(valeurTotale, specifier: "%.2f") €")
                        .font(.subheadline).foregroundColor(.secondary)
                    Text("Bourse simulée dans RobyOS, aucun vrai argent.")
                        .font(.caption).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Color.green.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                ForEach(actions) { action in
                    let p = prixDe(action)
                    let variation = (p - action.prixBase) / action.prixBase * 100
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(action.symbole).font(.headline)
                            Text(action.nom).font(.caption).foregroundColor(.secondary)
                            Text("Tu as : \(portefeuille[action.symbole] ?? 0) action(s)")
                                .font(.caption2).foregroundColor(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(p, specifier: "%.2f") €").font(.headline)
                            Text("\(variation >= 0 ? "+" : "")\(variation, specifier: "%.1f") %")
                                .font(.caption.weight(.bold))
                                .foregroundColor(variation >= 0 ? .green : .red)
                        }
                        VStack(spacing: 6) {
                            Button("Acheter") { acheter(action) }
                                .font(.caption.weight(.bold)).foregroundColor(.white)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(argent >= p ? Color.green : Color.gray)
                                .clipShape(Capsule())
                                .disabled(argent < p)
                            Button("Vendre") { vendre(action) }
                                .font(.caption.weight(.bold)).foregroundColor(.white)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background((portefeuille[action.symbole] ?? 0) > 0 ? Color.red : Color.gray)
                                .clipShape(Capsule())
                                .disabled((portefeuille[action.symbole] ?? 0) == 0)
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                HStack(spacing: 12) {
                    Button {
                        bougerMarche()
                    } label: {
                        Label("Faire bouger le marché", systemImage: "arrow.triangle.2.circlepath")
                            .font(.headline).foregroundColor(.white)
                            .padding(.horizontal, 18).padding(.vertical, 12)
                            .background(Color.blue).clipShape(Capsule())
                    }
                    Button("Réinitialiser") {
                        argent = 1000
                        portefeuilleJSON = ""
                        prix = [:]
                    }
                    .font(.subheadline.weight(.semibold)).foregroundColor(.red)
                }
            }
            .padding(18)
            .padding(.bottom, 44)
        }
    }

    private func sauvegarder(_ dict: [String: Int]) {
        if let donnees = try? JSONEncoder().encode(dict) {
            portefeuilleJSON = String(data: donnees, encoding: .utf8) ?? ""
        }
    }
    private func acheter(_ action: ActionBourse) {
        let p = prixDe(action)
        guard argent >= p else { return }
        argent -= p
        var dict = portefeuille
        dict[action.symbole] = (dict[action.symbole] ?? 0) + 1
        sauvegarder(dict)
        SonsRobyOS.jouer(.clic)
    }
    private func vendre(_ action: ActionBourse) {
        var dict = portefeuille
        guard (dict[action.symbole] ?? 0) > 0 else { return }
        dict[action.symbole] = (dict[action.symbole] ?? 0) - 1
        argent += prixDe(action)
        sauvegarder(dict)
        SonsRobyOS.jouer(.succes)
    }
    private func bougerMarche() {
        for action in actions {
            let actuel = prixDe(action)
            let facteur = 1 + Double.random(in: -0.08...0.09)
            prix[action.symbole] = max(1, actuel * facteur)
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}

// MARK: Maison (simulée)

struct MaisonView: View {
    private let accessoires: [(String, String)] = [
        ("Lampe salon", "lightbulb.fill"), ("Lampe chambre", "lamp.desk.fill"),
        ("TV", "tv.fill"), ("Ventilateur", "fan.fill"),
        ("Enceinte", "hifispeaker.fill"), ("Guirlande", "sparkles"),
        ("Store", "blinds.horizontal.closed"), ("Climatisation", "snowflake")
    ]
    @AppStorage("maisonAllumesCSV") private var allumesCSV = ""
    @AppStorage("maisonLuminosite") private var luminosite = 0.8
    @AppStorage("maisonTemperature") private var temperature = 21

    private var allumes: Set<String> { tweaksInstalles(allumesCSV) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Maison simulée dans RobyOS : elle ne contrôle pas ta vraie maison.")
                    .font(.caption).foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 10) {
                    scene("Cinéma", "film.fill") {
                        appliquer(["TV", "Enceinte", "Guirlande"], luminosite: 0.25)
                    }
                    scene("Réveil", "sunrise.fill") {
                        appliquer(["Lampe salon", "Lampe chambre", "Store"], luminosite: 1.0)
                    }
                    scene("Tout éteindre", "moon.fill") {
                        appliquer([], luminosite: 0.5)
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(accessoires, id: \.0) { nom, symbole in
                        let actif = allumes.contains(nom)
                        Button { basculer(nom) } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                Image(systemName: symbole)
                                    .font(.title2)
                                    .foregroundColor(actif ? .orange : .secondary)
                                Text(nom).font(.headline).foregroundColor(.primary)
                                Text(actif ? "Allumé" : "Éteint")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(actif ? .green : .secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(actif ? Color.orange.opacity(0.16) : Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                        .buttonStyle(StyleAppuiElastique())
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Label("Luminosité des lampes : \(Int(luminosite * 100)) %", systemImage: "sun.max.fill")
                        .font(.subheadline.weight(.semibold))
                    Slider(value: $luminosite, in: 0...1).tint(.orange)
                    Stepper("Température : \(temperature) °C", value: $temperature, in: 16...28)
                        .font(.subheadline.weight(.semibold))
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(18)
            .padding(.bottom, 44)
        }
    }

    private func scene(_ titre: String, _ symbole: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbole).font(.title3)
                Text(titre).font(.caption.weight(.bold)).lineLimit(1)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(LinearGradient(colors: [.orange, .pink], startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(StyleAppuiElastique())
    }
    private func appliquer(_ noms: [String], luminosite nouvelle: Double) {
        allumesCSV = noms.sorted().joined(separator: ",")
        luminosite = nouvelle
        SonsRobyOS.jouer(.succes)
    }
    private func basculer(_ nom: String) {
        var ensemble = allumes
        if ensemble.contains(nom) { ensemble.remove(nom) } else { ensemble.insert(nom) }
        allumesCSV = ensemble.sorted().joined(separator: ",")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}

// MARK: Raccourcis

struct RaccourciRoby: Codable, Identifiable, Equatable {
    var id = UUID()
    var nom: String
    var action: String
}

struct RaccourcisView: View {
    private let actionsPossibles = ["Heure", "Dé", "Pile ou face", "Compliment", "Batterie", "Compte à rebours"]
    private let integres: [RaccourciRoby] = [
        RaccourciRoby(nom: "Quelle heure ?", action: "Heure"),
        RaccourciRoby(nom: "Lancer un dé", action: "Dé"),
        RaccourciRoby(nom: "Pile ou face", action: "Pile ou face"),
        RaccourciRoby(nom: "Dis-moi un truc gentil", action: "Compliment"),
        RaccourciRoby(nom: "Ma batterie", action: "Batterie"),
        RaccourciRoby(nom: "Minuteur 10 s", action: "Compte à rebours")
    ]
    @AppStorage("raccourcisJSON") private var json = ""
    @AppStorage("nomAffiche") private var nomAffiche = "Roby"
    @State private var resultat = "Touche un raccourci pour le lancer."
    @State private var nouveauNom = ""
    @State private var nouvelleAction = "Dé"
    @State private var compte = 0
    private let minuteur = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var personnalises: [RaccourciRoby] {
        (try? JSONDecoder().decode([RaccourciRoby].self, from: Data(json.utf8))) ?? []
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text(compte > 0 ? "Compte à rebours : \(compte) s" : resultat)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Color.blue.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(integres + personnalises) { raccourci in
                        Button { lancer(raccourci) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: "bolt.fill").foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(LinearGradient(colors: [.blue, .purple],
                                                               startPoint: .top, endPoint: .bottom))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                Text(raccourci.nom).font(.headline).foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                Text(raccourci.action).font(.caption).foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                        .buttonStyle(StyleAppuiElastique())
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Créer mon raccourci").font(.headline)
                    TextField("Nom du raccourci", text: $nouveauNom)
                        .textFieldStyle(.roundedBorder)
                    Picker("Action", selection: $nouvelleAction) {
                        ForEach(actionsPossibles, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    Button("Ajouter le raccourci") { ajouter() }
                        .font(.headline).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(nouveauNom.trimmingCharacters(in: .whitespaces).isEmpty ? Color.gray : Color.blue)
                        .clipShape(Capsule())
                        .disabled(nouveauNom.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(18)
            .padding(.bottom, 44)
        }
        .onReceive(minuteur) { _ in
            guard compte > 0 else { return }
            compte -= 1
            if compte == 0 {
                resultat = "Ding ! Compte à rebours terminé."
                SonsRobyOS.jouer(.succes)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }

    private func lancer(_ raccourci: RaccourciRoby) {
        SonsRobyOS.jouer(.clic)
        switch raccourci.action {
        case "Heure":
            resultat = "Il est \(heureTexte(Date())), \(dateTexte(Date()))."
        case "Dé":
            resultat = "Le dé donne : \(Int.random(in: 1...6))"
        case "Pile ou face":
            resultat = Bool.random() ? "Pile !" : "Face !"
        case "Compliment":
            resultat = ["\(nomAffiche), ton RobyOS est magnifique.",
                        "Bravo \(nomAffiche), tu codes comme un chef.",
                        "\(nomAffiche), les icônes V1 te vont très bien."].randomElement() ?? "Bravo !"
        case "Batterie":
            if let niveau = niveauBatterie() {
                resultat = "Batterie réelle de ton iPhone : \(niveau) %."
            } else {
                resultat = "Batterie inconnue pour l’instant."
            }
        case "Compte à rebours":
            compte = 10
            resultat = "Compte à rebours lancé : 10 s."
        default:
            resultat = "Raccourci lancé : \(raccourci.nom)"
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    private func ajouter() {
        let nom = nouveauNom.trimmingCharacters(in: .whitespaces)
        guard !nom.isEmpty else { return }
        let liste = personnalises + [RaccourciRoby(nom: nom, action: nouvelleAction)]
        if let donnees = try? JSONEncoder().encode(liste) {
            json = String(data: donnees, encoding: .utf8) ?? ""
        }
        nouveauNom = ""
        resultat = "Raccourci « \(nom) » créé !"
        SonsRobyOS.jouer(.succes)
    }
}

// MARK: Traduire

struct PhraseTraduction: Identifiable {
    var id: String { francais }
    var francais: String
    var anglais: String
    var espagnol: String
}

struct TraduireView: View {
    private let phrases: [PhraseTraduction] = [
        PhraseTraduction(francais: "Bonjour", anglais: "Hello", espagnol: "Hola"),
        PhraseTraduction(francais: "Merci", anglais: "Thank you", espagnol: "Gracias"),
        PhraseTraduction(francais: "Comment ça va ?", anglais: "How are you?", espagnol: "¿Cómo estás?"),
        PhraseTraduction(francais: "Je m’appelle Roby", anglais: "My name is Roby", espagnol: "Me llamo Roby"),
        PhraseTraduction(francais: "Où sont les toilettes ?", anglais: "Where are the toilets?", espagnol: "¿Dónde están los baños?"),
        PhraseTraduction(francais: "Je voudrais un café", anglais: "I would like a coffee", espagnol: "Quisiera un café"),
        PhraseTraduction(francais: "C’est génial", anglais: "That’s awesome", espagnol: "Es genial"),
        PhraseTraduction(francais: "À demain", anglais: "See you tomorrow", espagnol: "Hasta mañana"),
        PhraseTraduction(francais: "Bonne nuit", anglais: "Good night", espagnol: "Buenas noches"),
        PhraseTraduction(francais: "J’aime les jeux vidéo", anglais: "I love video games", espagnol: "Me encantan los videojuegos"),
        PhraseTraduction(francais: "Mon téléphone est déchargé", anglais: "My phone is out of battery", espagnol: "Mi teléfono no tiene batería"),
        PhraseTraduction(francais: "Au revoir", anglais: "Goodbye", espagnol: "Adiós")
    ]
    @State private var langue = "Anglais"
    @State private var recherche = ""
    @State private var choisie: PhraseTraduction? = nil
    @State private var copie = false

    private var filtrees: [PhraseTraduction] {
        phrases.filter { recherche.isEmpty || $0.francais.localizedCaseInsensitiveContains(recherche) }
    }
    private func traduction(_ phrase: PhraseTraduction) -> String {
        langue == "Anglais" ? phrase.anglais : phrase.espagnol
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Picker("Langue", selection: $langue) {
                    Text("Anglais").tag("Anglais")
                    Text("Espagnol").tag("Espagnol")
                }
                .pickerStyle(.segmented)

                TextField("Cherche une phrase en français", text: $recherche)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled(true)

                if let choisie {
                    VStack(spacing: 8) {
                        Text(choisie.francais).font(.subheadline).foregroundColor(.secondary)
                        Text(traduction(choisie))
                            .font(.title2.weight(.bold)).multilineTextAlignment(.center)
                        Button {
                            UIPasteboard.general.string = traduction(choisie)
                            copie = true
                            SonsRobyOS.jouer(.succes)
                        } label: {
                            Label(copie ? "Copié !" : "Copier la traduction", systemImage: "doc.on.doc.fill")
                                .font(.subheadline.weight(.bold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .background(Color.blue.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                ForEach(filtrees) { phrase in
                    Button {
                        choisie = phrase
                        copie = false
                        SonsRobyOS.jouer(.clic)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(phrase.francais).font(.headline).foregroundColor(.primary)
                                Text(traduction(phrase)).font(.subheadline).foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.secondary)
                        }
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                if filtrees.isEmpty {
                    Text("Phrase introuvable dans le dictionnaire RobyOS (12 phrases).")
                        .font(.subheadline).foregroundColor(.secondary)
                }
            }
            .padding(18)
            .padding(.bottom, 44)
        }
    }
}

// MARK: Boussole (simulée, sans capteur)

struct BoussoleView: View {
    @State private var angle: Double = 0

    private var cap: Int {
        let normalise = Int(angle.rounded()) % 360
        return normalise < 0 ? normalise + 360 : normalise
    }
    private var cardinal: String {
        switch cap {
        case 338...360, 0..<23: return "Nord"
        case 23..<68: return "Nord-Est"
        case 68..<113: return "Est"
        case 113..<158: return "Sud-Est"
        case 158..<203: return "Sud"
        case 203..<248: return "Sud-Ouest"
        case 248..<293: return "Ouest"
        default: return "Nord-Ouest"
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("\(cap)° · \(cardinal)")
                .font(.system(size: 38, weight: .bold, design: .rounded))
            ZStack {
                Circle().fill(Color(.secondarySystemBackground))
                    .frame(width: 300, height: 300)
                ForEach(0..<12, id: \.self) { i in
                    Capsule()
                        .fill(i == 0 ? Color.red : Color.secondary)
                        .frame(width: 4, height: i % 3 == 0 ? 22 : 12)
                        .offset(y: -132)
                        .rotationEffect(.degrees(Double(i) * 30 - angle))
                }
                ForEach(Array(["N", "E", "S", "O"].enumerated()), id: \.offset) { i, lettre in
                    Text(lettre)
                        .font(.title3.weight(.heavy))
                        .foregroundColor(lettre == "N" ? .red : .primary)
                        .offset(y: -104)
                        .rotationEffect(.degrees(Double(i) * 90 - angle))
                }
                Image(systemName: "location.north.fill")
                    .font(.system(size: 86))
                    .foregroundColor(.red)
                    .rotationEffect(.degrees(angle))
                Circle().fill(Color.primary).frame(width: 12, height: 12)
            }
            .gesture(DragGesture().onChanged { valeur in
                angle += Double(valeur.translation.width) * 0.02
            })

            HStack(spacing: 12) {
                boutonCap("−15°") { tourner(-15) }
                boutonCap("Tourner au hasard") {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                        angle = Double(Int.random(in: 0..<360))
                    }
                    SonsRobyOS.jouer(.clic)
                }
                boutonCap("+15°") { tourner(15) }
            }
            Text("Boussole simulée : tourne-la avec les boutons ou en glissant ton doigt. Elle n’utilise pas le vrai capteur de ton iPhone.")
                .font(.caption).foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer(minLength: 30)
        }
        .padding(.top, 10)
    }

    private func boutonCap(_ titre: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(titre)
                .font(.headline).foregroundColor(.white)
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(Color.red)
                .clipShape(Capsule())
        }
        .buttonStyle(StyleAppuiElastique())
    }
    private func tourner(_ delta: Double) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { angle += delta }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
