import SwiftUI
import UIKit

// MARK: - Notes

struct NoteRoby: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var titre: String
    var texte: String
    var modifiee: Date = Date()
}

struct NotesView: View {
    @AppStorage("notesJSON") private var notesJSON = ""
    @State private var notes: [NoteRoby] = []
    @State private var edition: NoteRoby? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("\(notes.count) note\(notes.count > 1 ? "s" : "")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    let nouvelle = NoteRoby(titre: "Nouvelle note", texte: "")
                    notes.insert(nouvelle, at: 0)
                    sauvegarder()
                    edition = nouvelle
                } label: {
                    Label("Nouvelle", systemImage: "square.and.pencil")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)

            if notes.isEmpty {
                Spacer()
                Image(systemName: "note.text")
                    .font(.system(size: 52))
                    .foregroundColor(.secondary)
                Text("Aucune note pour le moment.")
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                Spacer()
            } else {
                List {
                    ForEach(notes) { note in
                        Button { edition = note } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(note.titre.isEmpty ? "Sans titre" : note.titre)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                Text(note.texte.isEmpty ? "Note vide" : note.texte)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    .onDelete { indices in
                        notes.remove(atOffsets: indices)
                        sauvegarder()
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .onAppear(perform: charger)
        .sheet(item: $edition) { note in
            EditeurNote(note: note) { modifiee in
                if let i = notes.firstIndex(where: { $0.id == modifiee.id }) {
                    notes[i] = modifiee
                }
                notes.sort { $0.modifiee > $1.modifiee }
                sauvegarder()
            }
        }
    }

    private func charger() {
        guard let data = notesJSON.data(using: .utf8),
              let decodees = try? JSONDecoder().decode([NoteRoby].self, from: data) else {
            notes = [NoteRoby(titre: "Bienvenue dans RobyOS", texte: "Ceci est ta première note. Touche-la pour la modifier, ou crée-en une nouvelle avec le bouton Nouvelle.")]
            sauvegarder()
            return
        }
        notes = decodees
    }

    private func sauvegarder() {
        if let data = try? JSONEncoder().encode(notes),
           let texte = String(data: data, encoding: .utf8) {
            notesJSON = texte
        }
    }
}

struct EditeurNote: View {
    @Environment(\.dismiss) private var fermer
    @State var note: NoteRoby
    var enregistrer: (NoteRoby) -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                TextField("Titre", text: $note.titre)
                    .font(.title3.weight(.bold))
                    .textFieldStyle(.roundedBorder)
                TextEditor(text: $note.texte)
                    .font(.body)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.3)))
            }
            .padding()
            .navigationTitle("Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        note.modifiee = Date()
                        enregistrer(note)
                        fermer()
                    }
                }
            }
        }
    }
}

// MARK: - Calculatrice

struct CalculatriceView: View {
    @State private var affichage = "0"
    @State private var accumulateur: Double? = nil
    @State private var operation: String? = nil
    @State private var nouveauNombre = true

    private let touches: [[String]] = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ",", "="]
    ]

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Text(affichage)
                .font(.system(size: 64, weight: .light, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 24)

            ForEach(touches, id: \.self) { ligne in
                HStack(spacing: 12) {
                    ForEach(ligne, id: \.self) { touche in
                        Button { appuyer(touche) } label: {
                            Text(touche)
                                .font(.title.weight(.semibold))
                                .foregroundColor(couleurTexte(touche))
                                .frame(width: touche == "0" ? 156 : 72, height: 72)
                                .background(couleurFond(touche))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 36)
    }

    private func couleurFond(_ touche: String) -> Color {
        if ["÷", "×", "−", "+", "="].contains(touche) { return .orange }
        if ["C", "±", "%"].contains(touche) { return Color(.systemGray4) }
        return Color(red: 0.20, green: 0.20, blue: 0.22)
    }

    private func couleurTexte(_ touche: String) -> Color {
        ["C", "±", "%"].contains(touche) ? .black : .white
    }

    private func valeur() -> Double {
        Double(affichage.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private func formater(_ nombre: Double) -> String {
        if nombre.isNaN || nombre.isInfinite { return "Erreur" }
        if nombre == nombre.rounded() && abs(nombre) < 1e12 {
            return String(Int(nombre))
        }
        var texte = String(format: "%.8f", nombre)
        while texte.hasSuffix("0") { texte.removeLast() }
        if texte.hasSuffix(".") { texte.removeLast() }
        return texte.replacingOccurrences(of: ".", with: ",")
    }

    private func calculer() -> Double {
        guard let acc = accumulateur, let op = operation else { return valeur() }
        switch op {
        case "+": return acc + valeur()
        case "−": return acc - valeur()
        case "×": return acc * valeur()
        case "÷": return valeur() == 0 ? Double.nan : acc / valeur()
        default: return valeur()
        }
    }

    private func appuyer(_ touche: String) {
        switch touche {
        case "C":
            affichage = "0"; accumulateur = nil; operation = nil; nouveauNombre = true
        case "±":
            affichage = formater(-valeur())
        case "%":
            affichage = formater(valeur() / 100)
        case "+", "−", "×", "÷":
            if accumulateur != nil && operation != nil && !nouveauNombre {
                let resultat = calculer()
                affichage = formater(resultat)
                accumulateur = resultat
            } else {
                accumulateur = valeur()
            }
            operation = touche
            nouveauNombre = true
        case "=":
            let resultat = calculer()
            affichage = formater(resultat)
            accumulateur = nil; operation = nil; nouveauNombre = true
        case ",":
            if nouveauNombre { affichage = "0,"; nouveauNombre = false }
            else if !affichage.contains(",") { affichage += "," }
        default:
            if nouveauNombre || affichage == "0" || affichage == "Erreur" {
                affichage = touche
            } else if affichage.count < 12 {
                affichage += touche
            }
            nouveauNombre = false
        }
    }
}

// MARK: - Horloge

struct HorlogeView: View {
    @State private var onglet = 0

    var body: some View {
        VStack(spacing: 16) {
            Picker("Horloge", selection: $onglet) {
                Text("Chronomètre").tag(0)
                Text("Minuteur").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)

            if onglet == 0 { ChronometreView() } else { MinuteurView() }
            Spacer()
        }
        .padding(.top, 8)
    }
}

struct ChronometreView: View {
    @State private var secondes: Double = 0
    @State private var enCours = false
    private let minuteur = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 28) {
            Text(texteTemps(secondes, centiemes: true))
                .font(.system(size: 58, weight: .light, design: .rounded))
                .monospacedDigit()
                .padding(.top, 30)

            HStack(spacing: 44) {
                Button {
                    secondes = 0; enCours = false
                } label: {
                    Text("Réinitialiser")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 104, height: 104)
                        .background(Color(.systemGray))
                        .clipShape(Circle())
                }
                Button { enCours.toggle() } label: {
                    Text(enCours ? "Pause" : "Démarrer")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 104, height: 104)
                        .background(enCours ? Color.red : Color.green)
                        .clipShape(Circle())
                }
            }
        }
        .onReceive(minuteur) { _ in
            if enCours { secondes += 0.05 }
        }
    }
}

struct MinuteurView: View {
    @State private var minutes = 5
    @State private var restant: Double = 300
    @State private var enCours = false
    @State private var termine = false
    private let minuteur = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 22) {
            if termine {
                Label("Temps écoulé !", systemImage: "bell.fill")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.orange)
            }

            Text(texteTemps(restant, centiemes: false))
                .font(.system(size: 64, weight: .light, design: .rounded))
                .monospacedDigit()

            Stepper("Durée : \(minutes) min", value: $minutes, in: 1...120)
                .padding(.horizontal, 32)
                .onChange(of: minutes) { _, nouvelle in
                    if !enCours { restant = Double(nouvelle * 60); termine = false }
                }

            HStack(spacing: 44) {
                Button {
                    enCours = false; termine = false; restant = Double(minutes * 60)
                } label: {
                    Text("Annuler")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 104, height: 104)
                        .background(Color(.systemGray))
                        .clipShape(Circle())
                }
                Button {
                    if restant <= 0 { restant = Double(minutes * 60) }
                    termine = false
                    enCours.toggle()
                } label: {
                    Text(enCours ? "Pause" : "Démarrer")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 104, height: 104)
                        .background(enCours ? Color.red : Color.green)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.top, 16)
        .onReceive(minuteur) { _ in
            guard enCours else { return }
            restant -= 0.25
            if restant <= 0 {
                restant = 0; enCours = false; termine = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }
}

func texteTemps(_ total: Double, centiemes: Bool) -> String {
    let t = max(0, total)
    let minutes = Int(t) / 60
    let secondes = Int(t) % 60
    if centiemes {
        let cent = Int((t - floor(t)) * 100)
        return String(format: "%02d:%02d,%02d", minutes, secondes, cent)
    }
    return String(format: "%02d:%02d", minutes, secondes)
}

// MARK: - Messages simulés

struct MessageRoby: Identifiable {
    let id = UUID()
    var texte: String
    var deMoi: Bool
}

struct MessagesView: View {
    @State private var messages: [MessageRoby] = [
        MessageRoby(texte: "Salut Roby ! Bienvenue dans RobyOS.", deMoi: false),
        MessageRoby(texte: "Ceci est une conversation simulée, tout reste dans l’app.", deMoi: false)
    ]
    @State private var saisie = ""
    private let reponses = [
        "Bien reçu !",
        "RobyOS style iOS 18, ça te plaît ?",
        "Je suis une réponse automatique simulée.",
        "Essaie aussi le centre de contrôle et les réglages.",
        "Tout est local, aucun message n’est envoyé pour de vrai."
    ]
    @State private var indexReponse = 0

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(messages) { message in
                            HStack {
                                if message.deMoi { Spacer() }
                                Text(message.texte)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(message.deMoi ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(message.deMoi ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                if !message.deMoi { Spacer() }
                            }
                            .id(message.id)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: messages.count) { _, _ in
                    if let dernier = messages.last {
                        withAnimation { proxy.scrollTo(dernier.id, anchor: .bottom) }
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("Message simulé…", text: $saisie)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(envoyer)
                Button(action: envoyer) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(saisie.trimmingCharacters(in: .whitespaces).isEmpty ? .secondary : .blue)
                }
                .disabled(saisie.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 42)
        }
    }

    private func envoyer() {
        let texte = saisie.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !texte.isEmpty else { return }
        messages.append(MessageRoby(texte: texte, deMoi: true))
        saisie = ""
        let reponse = reponses[indexReponse % reponses.count]
        indexReponse += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            messages.append(MessageRoby(texte: reponse, deMoi: false))
        }
    }
}

// MARK: - Météo simulée

struct MeteoView: View {
    @State private var ville = "Paris"
    private let villes = ["Paris", "Lyon", "Marseille", "Lille", "Bordeaux"]

    private var temperature: Int {
        let base = ville.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return 8 + (base % 18)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Picker("Ville", selection: $ville) {
                    ForEach(villes, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)

                VStack(spacing: 4) {
                    Text(ville)
                        .font(.title.weight(.semibold))
                        .foregroundColor(.white)
                    Text("\(temperature)°")
                        .font(.system(size: 84, weight: .thin, design: .rounded))
                        .foregroundColor(.white)
                    Label("Éclaircies simulées", systemImage: "cloud.sun.fill")
                        .foregroundColor(.white)
                    Text("Max. \(temperature + 4)°  Min. \(temperature - 5)°")
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
                .background(LinearGradient(colors: [Color.blue, Color.cyan], startPoint: .top, endPoint: .bottom))
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Prochaines heures (simulé)")
                        .font(.headline)
                    ForEach(0..<6, id: \.self) { i in
                        HStack {
                            Text("\((9 + i * 3) % 24) h")
                                .frame(width: 52, alignment: .leading)
                            Image(systemName: i % 2 == 0 ? "sun.max.fill" : "cloud.fill")
                                .foregroundColor(i % 2 == 0 ? .orange : .secondary)
                            Spacer()
                            Text("\(temperature + i - 2)°")
                                .font(.headline)
                        }
                        if i < 5 { Divider() }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                Text("Météo de démonstration : aucune donnée réelle n’est récupérée.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(18)
            .padding(.bottom, 36)
        }
    }
}

// MARK: - Photos (dégradés originaux)

struct PhotosView: View {
    @State private var selection: Int? = nil
    private let degradees: [[Color]] = [
        [.blue, .purple], [.orange, .pink], [.green, .teal], [.red, .orange],
        [.indigo, .cyan], [.yellow, .orange], [.pink, .purple], [.mint, .blue],
        [.brown, .orange], [.gray, .black], [.teal, .green], [.purple, .indigo]
    ]

    var body: some View {
        Group {
            if let i = selection {
                ZStack(alignment: .topTrailing) {
                    LinearGradient(colors: degradees[i], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .ignoresSafeArea()
                    VStack {
                        Spacer()
                        Text("Fond original RobyOS n°\(i + 1)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.bottom, 60)
                    }
                    .frame(maxWidth: .infinity)
                    Button { selection = nil } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                    }
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 3), spacing: 3) {
                        ForEach(degradees.indices, id: \.self) { i in
                            Button { selection = i } label: {
                                LinearGradient(colors: degradees[i], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    .aspectRatio(1, contentMode: .fit)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text("Galerie de dégradés originaux créés pour RobyOS.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 14)
                        .padding(.bottom, 36)
                }
            }
        }
    }
}

// MARK: - Téléphone simulé

struct TelephoneView: View {
    @State private var numero = ""
    @State private var enAppel = false
    @State private var duree = 0
    private let minuteur = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let touches = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"]

    var body: some View {
        VStack(spacing: 18) {
            Text(numero.isEmpty ? "Numéro simulé" : numero)
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .foregroundColor(numero.isEmpty ? .secondary : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.top, 18)

            if enAppel {
                Text("Appel simulé en cours — \(texteTemps(Double(duree), centiemes: false))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.green)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 3), spacing: 16) {
                ForEach(touches, id: \.self) { touche in
                    Button {
                        if numero.count < 15 { numero += touche }
                    } label: {
                        Text(touche)
                            .font(.title.weight(.semibold))
                            .frame(width: 74, height: 74)
                            .background(Color(.systemGray6))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 36)

            HStack(spacing: 44) {
                Button {
                    if !numero.isEmpty { numero.removeLast() }
                } label: {
                    Image(systemName: "delete.left.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                        .frame(width: 64, height: 64)
                }
                Button {
                    if enAppel {
                        enAppel = false; duree = 0
                    } else if !numero.isEmpty {
                        enAppel = true; duree = 0
                    }
                } label: {
                    Image(systemName: enAppel ? "phone.down.fill" : "phone.fill")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                        .frame(width: 72, height: 72)
                        .background(enAppel ? Color.red : Color.green)
                        .clipShape(Circle())
                }
                Color.clear.frame(width: 64, height: 64)
            }

            Text("Aucun vrai appel n’est passé : tout est simulé dans RobyOS.")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding(.bottom, 36)
        .onReceive(minuteur) { _ in
            if enAppel { duree += 1 }
        }
    }
}
