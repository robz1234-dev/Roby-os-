import SwiftUI
import UIKit

// MARK: - Musique (lecteur simulé, données locales)

struct Piste: Identifiable {
    let id = UUID()
    let titre: String
    let artiste: String
    let duree: Double
    let couleurs: [Color]
}

struct MusiqueView: View {
    private let pistes: [Piste] = [
        Piste(titre: "Néon Drift", artiste: "Roby", duree: 187, couleurs: [.purple, .pink]),
        Piste(titre: "Train de Minuit", artiste: "Les Rails", duree: 214, couleurs: [.blue, .cyan]),
        Piste(titre: "Dauphin Volant", artiste: "Dolphy", duree: 163, couleurs: [.teal, .green]),
        Piste(titre: "Pôle Nord", artiste: "Santa Band", duree: 201, couleurs: [.red, .orange]),
        Piste(titre: "iOS 18 Forever", artiste: "RobyOS", duree: 178, couleurs: [.indigo, .blue])
    ]
    @State private var index = 0
    @State private var lecture = false
    @State private var position: Double = 0
    private let minuteur = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var piste: Piste { pistes[index] }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(LinearGradient(colors: piste.couleurs, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 250, height: 250)
                        .shadow(color: piste.couleurs.first?.opacity(0.5) ?? .clear, radius: 24, y: 12)
                    Image(systemName: "music.note")
                        .font(.system(size: 96, weight: .semibold))
                        .foregroundColor(.white.opacity(0.92))
                        .scaleEffect(lecture ? 1.06 : 1.0)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: lecture)
                }
                .padding(.top, 10)

                VStack(spacing: 3) {
                    Text(piste.titre).font(.title2.weight(.bold))
                    Text(piste.artiste).foregroundColor(.secondary)
                }

                VStack(spacing: 4) {
                    Slider(value: $position, in: 0...piste.duree)
                        .tint(.pink)
                    HStack {
                        Text(texteTemps(position, centiemes: false))
                        Spacer()
                        Text("-" + texteTemps(piste.duree - position, centiemes: false))
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal, 28)

                HStack(spacing: 44) {
                    Button { changer(-1) } label: {
                        Image(systemName: "backward.fill").font(.title)
                    }
                    Button { withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { lecture.toggle() } } label: {
                        Image(systemName: lecture ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 68))
                            .foregroundColor(.pink)
                    }
                    Button { changer(1) } label: {
                        Image(systemName: "forward.fill").font(.title)
                    }
                }
                .foregroundColor(.primary)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(pistes.indices, id: \.self) { i in
                        Button {
                            index = i; position = 0; lecture = true
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(LinearGradient(colors: pistes[i].couleurs, startPoint: .top, endPoint: .bottom))
                                    .frame(width: 44, height: 44)
                                    .overlay(Image(systemName: i == index && lecture ? "waveform" : "music.note")
                                        .foregroundColor(.white))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pistes[i].titre)
                                        .font(.headline)
                                        .foregroundColor(i == index ? .pink : .primary)
                                    Text(pistes[i].artiste)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(texteTemps(pistes[i].duree, centiemes: false))
                                    .font(.caption.monospacedDigit())
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        if i < pistes.count - 1 { Divider() }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 48)
            }
        }
        .onReceive(minuteur) { _ in
            guard lecture else { return }
            position += 0.25
            if position >= piste.duree { changer(1) }
        }
    }

    private func changer(_ delta: Int) {
        index = (index + delta + pistes.count) % pistes.count
        position = 0
    }
}

// MARK: - App Store simulé

struct AppStoreView: View {
    @AppStorage("storeInstalleesCSV") private var csv = ""
    private let apps: [(String, String, String, [Color])] = [
        ("Dolphy", "Boîte à outils poche", "fish.fill", [.blue, .cyan]),
        ("Neon Drift", "Course arcade néon", "car.fill", [.purple, .pink]),
        ("Rail Runner", "Course sur rails", "tram.fill", [.orange, .red]),
        ("VM iOS 27", "iPhone virtuel", "iphone", [.indigo, .blue]),
        ("Tweaks RobyOS", "Personnalisation", "paintbrush.fill", [.pink, .orange]),
        ("Photo Magic", "Filtres rigolos", "wand.and.stars", [.teal, .green])
    ]

    private var installees: Set<String> { tweaksInstalles(csv) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [.blue, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("À LA UNE").font(.caption.weight(.heavy)).foregroundColor(.white.opacity(0.8))
                        Text("Les apps de Roby").font(.title.weight(.bold)).foregroundColor(.white)
                        Text("Store simulé, tout est gratuit et local.")
                            .font(.subheadline).foregroundColor(.white.opacity(0.9))
                    }
                    .padding(18)
                }

                ForEach(apps, id: \.0) { app in
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(LinearGradient(colors: app.3, startPoint: .top, endPoint: .bottom))
                                .frame(width: 58, height: 58)
                            Image(systemName: app.2).font(.title2.weight(.semibold)).foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.0).font(.headline)
                            Text(app.1).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            var e = installees
                            if e.contains(app.0) { e.remove(app.0) } else { e.insert(app.0) }
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                csv = e.sorted().joined(separator: ",")
                            }
                        } label: {
                            Text(installees.contains(app.0) ? "OUVRIR" : "OBTENIR")
                                .font(.caption.weight(.heavy))
                                .foregroundColor(.blue)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Divider()
                }
                Text("Aucun vrai téléchargement : simulation RobyOS.")
                    .font(.caption).foregroundColor(.secondary)
                    .padding(.bottom, 48)
            }
            .padding(20)
        }
    }
}

// MARK: - Santé

struct SanteView: View {
    @AppStorage("santePas") private var pas = 4321
    @AppStorage("santeEau") private var eau = 3

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    Circle().stroke(Color.red.opacity(0.18), lineWidth: 20)
                        .frame(width: 210, height: 210)
                    Circle()
                        .trim(from: 0, to: min(1, Double(pas) / 10000))
                        .stroke(Color.red, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 210, height: 210)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: pas)
                    VStack(spacing: 2) {
                        Image(systemName: "figure.walk").font(.title2).foregroundColor(.red)
                        Text("\(pas)").font(.system(size: 40, weight: .bold, design: .rounded))
                        Text("pas / 10 000").font(.caption).foregroundColor(.secondary)
                    }
                }
                .padding(.top, 12)

                HStack(spacing: 12) {
                    Button { withAnimation { pas += 250 } } label: {
                        Label("+250 pas", systemImage: "plus.circle.fill")
                            .font(.headline).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(Color.red).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    Button { withAnimation { pas = 0 } } label: {
                        Text("Remettre à 0")
                            .font(.headline).foregroundColor(.red)
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(Color.red.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Label("Eau bue : \(eau) verre\(eau > 1 ? "s" : "")", systemImage: "drop.fill")
                        .font(.headline).foregroundColor(.blue)
                    HStack(spacing: 8) {
                        ForEach(0..<8, id: \.self) { i in
                            Image(systemName: i < eau ? "drop.fill" : "drop")
                                .foregroundColor(.blue.opacity(i < eau ? 1 : 0.3))
                                .font(.title3)
                                .onTapGesture { withAnimation(.spring()) { eau = i + 1 } }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                Text("Données locales de démonstration, pas de vrai capteur santé.")
                    .font(.caption).foregroundColor(.secondary)
                    .padding(.bottom, 48)
            }
            .padding(20)
        }
    }
}

// MARK: - Cartes (plan dessiné)

struct CartesView: View {
    @State private var zoom: Double = 1
    @State private var selection = "Maison de Roby"
    private let lieux: [(String, CGFloat, CGFloat, Color)] = [
        ("Maison de Roby", 0.30, 0.35, .blue),
        ("Parc Néon", 0.68, 0.28, .green),
        ("Gare des Rails", 0.55, 0.62, .orange),
        ("Plage Dolphy", 0.22, 0.78, .cyan),
        ("Montagne iOS 18", 0.82, 0.80, .purple)
    ]

    var body: some View {
        VStack(spacing: 14) {
            GeometryReader { geo in
                ZStack {
                    LinearGradient(colors: [Color(red: 0.85, green: 0.93, blue: 0.82),
                                            Color(red: 0.75, green: 0.88, blue: 0.95)],
                                   startPoint: .top, endPoint: .bottom)
                    // Rues dessinées
                    ForEach(0..<6, id: \.self) { i in
                        Rectangle().fill(Color.white.opacity(0.85))
                            .frame(width: geo.size.width, height: 10)
                            .position(x: geo.size.width / 2, y: geo.size.height * CGFloat(i) / 5)
                        Rectangle().fill(Color.white.opacity(0.85))
                            .frame(width: 10, height: geo.size.height)
                            .position(x: geo.size.width * CGFloat(i) / 5, y: geo.size.height / 2)
                    }
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: geo.size.height * 0.9))
                        p.addCurve(to: CGPoint(x: geo.size.width, y: geo.size.height * 0.55),
                                   control1: CGPoint(x: geo.size.width * 0.35, y: geo.size.height * 0.7),
                                   control2: CGPoint(x: geo.size.width * 0.6, y: geo.size.height * 0.95))
                    }
                    .stroke(Color.cyan.opacity(0.7), lineWidth: 16)

                    ForEach(lieux, id: \.0) { lieu in
                        Button { withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { selection = lieu.0 } } label: {
                            VStack(spacing: 1) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.system(size: selection == lieu.0 ? 38 : 28))
                                    .foregroundColor(lieu.3)
                                    .shadow(radius: 3, y: 2)
                                if selection == lieu.0 {
                                    Text(lieu.0)
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 7).padding(.vertical, 3)
                                        .background(Color.white)
                                        .clipShape(Capsule())
                                        .shadow(radius: 2)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .position(x: geo.size.width * lieu.1, y: geo.size.height * lieu.2)
                    }
                }
                .scaleEffect(zoom)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .frame(height: 420)
            .padding(.horizontal, 16)

            VStack(spacing: 8) {
                Label(selection, systemImage: "location.fill")
                    .font(.headline)
                HStack {
                    Image(systemName: "minus.magnifyingglass")
                    Slider(value: $zoom, in: 1...1.8).tint(.green)
                    Image(systemName: "plus.magnifyingglass")
                }
                Text("Plan dessiné dans RobyOS, pas de vraie carte GPS.")
                    .font(.caption).foregroundColor(.secondary)
            }
            .padding(.horizontal, 24)
            Spacer()
        }
        .padding(.top, 8)
        .padding(.bottom, 40)
    }
}

// MARK: - Fichiers

struct FichiersView: View {
    @AppStorage("fichiersJSON") private var json = ""
    @State private var fichiers: [String] = []
    @State private var nouveauNom = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("Nom du nouveau fichier", text: $nouveauNom)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(ajouter)
                Button(action: ajouter) {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
                .disabled(nouveauNom.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 20)

            List {
                ForEach(fichiers, id: \.self) { nom in
                    HStack(spacing: 12) {
                        Image(systemName: nom.hasSuffix("/") ? "folder.fill" : "doc.fill")
                            .foregroundColor(nom.hasSuffix("/") ? .blue : .gray)
                            .font(.title3)
                        Text(nom.replacingOccurrences(of: "/", with: ""))
                        Spacer()
                        Text(nom.hasSuffix("/") ? "Dossier" : "Fichier")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }
                .onDelete { indices in
                    fichiers.remove(atOffsets: indices)
                    sauvegarder()
                }
            }
            .listStyle(.insetGrouped)
            Text("Glisse un élément vers la gauche pour le supprimer. Tout reste dans RobyOS.")
                .font(.caption).foregroundColor(.secondary)
                .padding(.bottom, 44)
        }
        .onAppear(perform: charger)
    }

    private func charger() {
        if let data = json.data(using: .utf8),
           let decode = try? JSONDecoder().decode([String].self, from: data), !decode.isEmpty {
            fichiers = decode
        } else {
            fichiers = ["RobyOS/", "Notes importantes.txt", "Idées de jeux.txt", "Dolphy/", "Fonds d’écran/"]
            sauvegarder()
        }
    }

    private func ajouter() {
        let nom = nouveauNom.trimmingCharacters(in: .whitespaces)
        guard !nom.isEmpty, !fichiers.contains(nom) else { return }
        withAnimation(.spring()) { fichiers.insert(nom, at: 0) }
        nouveauNom = ""
        sauvegarder()
    }

    private func sauvegarder() {
        if let data = try? JSONEncoder().encode(fichiers),
           let texte = String(data: data, encoding: .utf8) { json = texte }
    }
}

// MARK: - Rappels

struct Rappel: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var titre: String
    var fait: Bool = false
}

struct RappelsView: View {
    @AppStorage("rappelsJSON") private var json = ""
    @State private var rappels: [Rappel] = []
    @State private var saisie = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("Nouveau rappel", text: $saisie)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(ajouter)
                Button(action: ajouter) {
                    Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(.orange)
                }
                .disabled(saisie.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 20)

            List {
                ForEach(rappels) { rappel in
                    Button {
                        if let i = rappels.firstIndex(where: { $0.id == rappel.id }) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                rappels[i].fait.toggle()
                            }
                            sauvegarder()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: rappel.fait ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundColor(rappel.fait ? .orange : .secondary)
                            Text(rappel.titre)
                                .foregroundColor(rappel.fait ? .secondary : .primary)
                                .strikethrough(rappel.fait)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { indices in
                    rappels.remove(atOffsets: indices)
                    sauvegarder()
                }
            }
            .listStyle(.insetGrouped)
            Text("\(rappels.filter { !$0.fait }.count) rappel(s) à faire • sauvegardés dans RobyOS")
                .font(.caption).foregroundColor(.secondary)
                .padding(.bottom, 44)
        }
        .onAppear(perform: charger)
    }

    private func charger() {
        if let data = json.data(using: .utf8),
           let decode = try? JSONDecoder().decode([Rappel].self, from: data) {
            rappels = decode
        } else {
            rappels = [Rappel(titre: "Tester RobyOS sur mon iPhone 11"),
                       Rappel(titre: "Installer un tweak dans Tweaks"),
                       Rappel(titre: "Signer l’IPA avec SideStore")]
            sauvegarder()
        }
    }

    private func ajouter() {
        let titre = saisie.trimmingCharacters(in: .whitespaces)
        guard !titre.isEmpty else { return }
        withAnimation(.spring()) { rappels.insert(Rappel(titre: titre), at: 0) }
        saisie = ""
        sauvegarder()
    }

    private func sauvegarder() {
        if let data = try? JSONEncoder().encode(rappels),
           let texte = String(data: data, encoding: .utf8) { json = texte }
    }
}

// MARK: - Calendrier

struct CalendrierView: View {
    @AppStorage("evenementsJSON") private var json = ""
    @State private var evenements: [String: String] = [:]
    @State private var jourChoisi = Calendar.current.component(.day, from: Date())
    @State private var saisie = ""

    private var maintenant: Date { Date() }
    private var joursDansMois: Int {
        Calendar.current.range(of: .day, in: .month, for: maintenant)?.count ?? 30
    }
    private var premierJourSemaine: Int {
        let composantes = Calendar.current.dateComponents([.year, .month], from: maintenant)
        guard let premier = Calendar.current.date(from: composantes) else { return 0 }
        // Lundi = 0
        return (Calendar.current.component(.weekday, from: premier) + 5) % 7
    }
    private var titreMois: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: maintenant).capitalized
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(titreMois).font(.title2.weight(.bold))

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 8) {
                    ForEach(Array(["L", "M", "M", "J", "V", "S", "D"].enumerated()), id: \.offset) { _, lettre in
                        Text(lettre).font(.caption.weight(.bold)).foregroundColor(.secondary)
                    }
                    ForEach(0..<premierJourSemaine, id: \.self) { _ in Color.clear.frame(height: 42) }
                    ForEach(1...joursDansMois, id: \.self) { jour in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { jourChoisi = jour }
                        } label: {
                            VStack(spacing: 1) {
                                Text("\(jour)")
                                    .font(.headline)
                                    .foregroundColor(jour == jourChoisi ? .white : .primary)
                                Circle()
                                    .fill(evenements["\(jour)"] != nil ? (jour == jourChoisi ? Color.white : Color.red) : Color.clear)
                                    .frame(width: 5, height: 5)
                            }
                            .frame(width: 42, height: 42)
                            .background(jour == jourChoisi ? Color.red : Color(.systemGray6))
                            .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Événement du \(jourChoisi)")
                        .font(.headline)
                    if let ev = evenements["\(jourChoisi)"] {
                        Label(ev, systemImage: "calendar.badge.clock")
                            .foregroundColor(.red)
                    } else {
                        Text("Rien ce jour-là.").foregroundColor(.secondary)
                    }
                    HStack(spacing: 10) {
                        TextField("Ajouter un événement", text: $saisie)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit(ajouter)
                        Button("OK", action: ajouter)
                            .font(.headline)
                            .disabled(saisie.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.bottom, 48)
            }
            .padding(.top, 8)
        }
        .onAppear(perform: charger)
    }

    private func charger() {
        if let data = json.data(using: .utf8),
           let decode = try? JSONDecoder().decode([String: String].self, from: data) {
            evenements = decode
        }
    }

    private func ajouter() {
        let texte = saisie.trimmingCharacters(in: .whitespaces)
        guard !texte.isEmpty else { return }
        evenements["\(jourChoisi)"] = texte
        saisie = ""
        if let data = try? JSONEncoder().encode(evenements),
           let s = String(data: data, encoding: .utf8) { json = s }
    }
}

// MARK: - Appareil photo simulé

struct CameraView: View {
    @State private var mode = "PHOTO"
    @State private var flash = false
    @State private var captures = 0
    @State private var zoom: Double = 1
    private let modes = ["VIDÉO", "PHOTO", "PORTRAIT", "PANO"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.25, green: 0.55, blue: 0.95),
                                    Color(red: 0.55, green: 0.80, blue: 0.55),
                                    Color(red: 0.15, green: 0.45, blue: 0.25)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .scaleEffect(zoom)

            Circle().fill(Color.yellow.opacity(0.9))
                .frame(width: 90, height: 90)
                .offset(x: 110, y: -230)
                .blur(radius: 2)
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 180))
                .foregroundColor(Color(red: 0.12, green: 0.30, blue: 0.22).opacity(0.85))
                .offset(y: 120)

            // Cadre de visée
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.7), lineWidth: 1.5)
                .frame(width: 240, height: 240)

            if flash { Color.white.ignoresSafeArea().transition(.opacity) }

            VStack(spacing: 16) {
                HStack {
                    BadgeSimulation()
                    Spacer()
                    Label("\(captures) photo\(captures > 1 ? "s" : "")", systemImage: "photo.stack")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Color.black.opacity(0.4))
                        .clipShape(Capsule())
                }
                Spacer()

                HStack(spacing: 10) {
                    ForEach([1.0, 1.5, 2.0], id: \.self) { z in
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { zoom = z }
                        } label: {
                            Text(z == 1 ? "1×" : (z == 1.5 ? "1,5×" : "2×"))
                                .font(.caption.weight(.bold))
                                .foregroundColor(zoom == z ? .yellow : .white)
                                .frame(width: 44, height: 44)
                                .background(Color.black.opacity(0.45))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 22) {
                    ForEach(modes, id: \.self) { m in
                        Button { withAnimation { mode = m } } label: {
                            Text(m)
                                .font(.caption.weight(.heavy))
                                .foregroundColor(mode == m ? .yellow : .white.opacity(0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button(action: capturer) {
                    ZStack {
                        Circle().stroke(Color.white, lineWidth: 5).frame(width: 76, height: 76)
                        Circle().fill(mode == "VIDÉO" ? Color.red : Color.white).frame(width: 62, height: 62)
                    }
                }
                .buttonStyle(.plain)
                .padding(.bottom, 52)
            }
            .padding(20)
        }
    }

    private func capturer() {
        withAnimation(.easeOut(duration: 0.08)) { flash = true }
        captures += 1
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.easeIn(duration: 0.25)) { flash = false }
        }
    }
}

// MARK: - Mail (boîte locale)

struct Courriel: Identifiable {
    let id = UUID()
    var expediteur: String
    var objet: String
    var corps: String
    var lu: Bool = false
}

struct MailView: View {
    @State private var courriels: [Courriel] = [
        Courriel(expediteur: "RobyOS", objet: "Bienvenue dans RobyOS 2.0",
                 corps: "Salut Roby ! Nouvelles apps, animations façon iOS, Dopamine simulé et vraie icône. Tout ça dans ton app style iOS 18."),
        Courriel(expediteur: "Dolphy", objet: "Ton dauphin te dit bonjour",
                 corps: "N’oublie pas de tester Dolphy sur ton iPhone 11 : plein écran, NFC, TV et chat."),
        Courriel(expediteur: "Neon Drift", objet: "Nouvelle course disponible",
                 corps: "La piste néon t’attend. Bats ton record et débloque la voiture dorée !")
    ]
    @State private var ouvert: Courriel? = nil
    @State private var composer = false
    @State private var objetSaisie = ""
    @State private var corpsSaisie = ""

    var body: some View {
        Group {
            if let mail = ouvert {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Button { withAnimation { ouvert = nil } } label: {
                            Label("Boîte de réception", systemImage: "chevron.left")
                                .font(.headline)
                        }
                        Text(mail.objet).font(.title2.weight(.bold))
                        Text("De : \(mail.expediteur)").font(.subheadline).foregroundColor(.secondary)
                        Divider()
                        Text(mail.corps).font(.body)
                        Spacer(minLength: 60)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }
            } else {
                VStack(spacing: 0) {
                    HStack {
                        Text("\(courriels.filter { !$0.lu }.count) non lu(s)")
                            .font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Button { composer = true } label: {
                            Label("Écrire", systemImage: "square.and.pencil")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)

                    List {
                        ForEach(courriels) { mail in
                            Button {
                                if let i = courriels.firstIndex(where: { $0.id == mail.id }) {
                                    courriels[i].lu = true
                                    ouvert = courriels[i]
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(mail.lu ? Color.clear : Color.blue)
                                        .frame(width: 10, height: 10)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(mail.expediteur).font(.headline).foregroundColor(.primary)
                                        Text(mail.objet).font(.subheadline).foregroundColor(.primary).lineLimit(1)
                                        Text(mail.corps).font(.caption).foregroundColor(.secondary).lineLimit(2)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { courriels.remove(atOffsets: $0) }
                    }
                    .listStyle(.insetGrouped)
                    Text("Boîte locale simulée : aucun vrai e-mail n’est envoyé ni reçu.")
                        .font(.caption).foregroundColor(.secondary)
                        .padding(.bottom, 44)
                }
            }
        }
        .sheet(isPresented: $composer) {
            NavigationStack {
                VStack(spacing: 12) {
                    TextField("Objet", text: $objetSaisie)
                        .textFieldStyle(.roundedBorder)
                    TextEditor(text: $corpsSaisie)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.3)))
                }
                .padding()
                .navigationTitle("Nouveau message")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Annuler") { composer = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Envoyer") {
                            courriels.insert(Courriel(expediteur: "Moi (envoyé)",
                                                      objet: objetSaisie.isEmpty ? "Sans objet" : objetSaisie,
                                                      corps: corpsSaisie, lu: true), at: 0)
                            objetSaisie = ""; corpsSaisie = ""
                            composer = false
                        }
                    }
                }
            }
        }
    }
}
