import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - Modèle des apps installées DANS RobyOS (simulation)

struct AppInstallee: Codable, Identifiable, Equatable {
    var id: String { bundleID }
    var nom: String
    var bundleID: String
    var version: String
    var iconeBase64: String? = nil
    /// Icône dessinée façon V1 pour les exemples intégrés (symbole + dégradé RGB).
    var symbole: String? = nil
    var couleursRGB: [Double]? = nil
    var tailleOctets: Int = 0
}

extension AppInstallee {
    var symboleDessine: String? {
        if let symbole { return symbole }
        switch bundleID {
        case "com.roby.dolphy": return "fish.fill"
        case "com.roby.neondrift": return "car.fill"
        case "com.roby.subwayrunner": return "tram.fill"
        default: return nil
        }
    }
    var couleursDessinees: [Color] {
        if let c = couleursRGB, c.count == 6 {
            return [Color(red: c[0], green: c[1], blue: c[2]),
                    Color(red: c[3], green: c[4], blue: c[5])]
        }
        return [.teal, .blue]
    }
}

func appsInstallees(depuis json: String) -> [AppInstallee] {
    guard let donnees = json.data(using: .utf8),
          let apps = try? JSONDecoder().decode([AppInstallee].self, from: donnees) else { return [] }
    return apps
}

func jsonAppsInstallees(_ apps: [AppInstallee]) -> String {
    guard let donnees = try? JSONEncoder().encode(apps) else { return "" }
    return String(data: donnees, encoding: .utf8) ?? ""
}

struct IconeInstallee: View {
    var app: AppInstallee
    var taille: CGFloat

    var body: some View {
        Group {
            if let base64 = app.iconeBase64,
               let donnees = Data(base64Encoded: base64),
               let image = UIImage(data: donnees) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                // Icône dessinée façon V1 (exemples intégrés, aucune image PNG)
                ZStack {
                    LinearGradient(colors: app.couleursDessinees, startPoint: .top, endPoint: .bottom)
                    if let symbole = app.symboleDessine {
                        Image(systemName: symbole)
                            .font(.system(size: taille * 0.44, weight: .semibold))
                            .foregroundColor(.white)
                    } else {
                        Text(String(app.nom.prefix(1)).uppercased())
                            .font(.system(size: taille * 0.5, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .frame(width: taille, height: taille)
        .clipShape(RoundedRectangle(cornerRadius: taille * 0.24, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
    }
}

// MARK: - Lecture réelle d'un fichier .ipa (zip + Info.plist + icône)

enum ErreurIPA: LocalizedError {
    case pasUnZip, pasDePlist, plistIllisible, tropGros, zip64
    var errorDescription: String? {
        switch self {
        case .pasUnZip: return "Ce fichier n'est pas un .ipa valide (zip introuvable)."
        case .pasDePlist: return "Aucun Payload/*.app/Info.plist trouvé dans ce .ipa."
        case .plistIllisible: return "Info.plist illisible dans ce .ipa."
        case .tropGros: return "Fichier trop gros pour RobyOS (300 Mo max)."
        case .zip64: return "Format ZIP64 non pris en charge par RobyOS."
        }
    }
}

struct EntreeZip {
    var nom: String
    var methode: Int
    var tailleCompressee: Int
    var decalageDonnees: Int
}

func u16(_ d: Data, _ o: Int) -> Int { Int(d[o]) | (Int(d[o + 1]) << 8) }
func u32(_ d: Data, _ o: Int) -> Int {
    Int(d[o]) | (Int(d[o + 1]) << 8) | (Int(d[o + 2]) << 16) | (Int(d[o + 3]) << 24)
}

func entreesZip(_ d: Data) throws -> [EntreeZip] {
    guard d.count > 22 else { throw ErreurIPA.pasUnZip }
    // Cherche l'enregistrement de fin de répertoire central (EOCD)
    var eocd: Int? = nil
    let debut = max(0, d.count - 65557)
    var i = d.count - 22
    while i >= debut {
        if u32(d, i) == 0x06054b50 { eocd = i; break }
        i -= 1
    }
    guard let fin = eocd else { throw ErreurIPA.pasUnZip }
    let nombre = u16(d, fin + 10)
    var pos = u32(d, fin + 16)
    var entrees: [EntreeZip] = []
    for _ in 0..<nombre {
        guard pos + 46 <= d.count, u32(d, pos) == 0x02014b50 else { break }
        let methode = u16(d, pos + 10)
        let tailleComp = u32(d, pos + 20)
        let nomLen = u16(d, pos + 28)
        let extraLen = u16(d, pos + 30)
        let commentaireLen = u16(d, pos + 32)
        let decalageLocal = u32(d, pos + 42)
        if tailleComp == 0xFFFFFFFF || decalageLocal == 0xFFFFFFFF { throw ErreurIPA.zip64 }
        let nomData = d.subdata(in: (pos + 46)..<min(d.count, pos + 46 + nomLen))
        let nom = String(data: nomData, encoding: .utf8) ?? ""
        var decalageDonnees = -1
        if decalageLocal + 30 <= d.count, u32(d, decalageLocal) == 0x04034b50 {
            decalageDonnees = decalageLocal + 30 + u16(d, decalageLocal + 26) + u16(d, decalageLocal + 28)
        }
        if decalageDonnees >= 0 {
            entrees.append(EntreeZip(nom: nom, methode: methode,
                                     tailleCompressee: tailleComp, decalageDonnees: decalageDonnees))
        }
        pos += 46 + nomLen + extraLen + commentaireLen
    }
    if entrees.isEmpty { throw ErreurIPA.pasUnZip }
    return entrees
}

func extraire(_ entree: EntreeZip, de d: Data) -> Data? {
    let fin = min(d.count, entree.decalageDonnees + entree.tailleCompressee)
    guard entree.decalageDonnees < fin else { return nil }
    let brut = d.subdata(in: entree.decalageDonnees..<fin)
    switch entree.methode {
    case 0: return brut
    case 8: return gonfler([UInt8](brut))
    default: return nil
    }
}

struct InfoIPA {
    var nom: String
    var bundleID: String
    var version: String
    var iconeBase64: String?
}

func analyserIPA(_ d: Data) throws -> InfoIPA {
    if d.count > 300 * 1024 * 1024 { throw ErreurIPA.tropGros }
    let entrees = try entreesZip(d)
    guard let entreePlist = entrees.first(where: {
        $0.nom.hasPrefix("Payload/") && $0.nom.hasSuffix(".app/Info.plist")
    }), let plistData = extraire(entreePlist, de: d) else { throw ErreurIPA.pasDePlist }

    guard let objet = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil),
          let plist = objet as? [String: Any] else { throw ErreurIPA.plistIllisible }

    let nom = (plist["CFBundleDisplayName"] as? String)
        ?? (plist["CFBundleName"] as? String) ?? "App sans nom"
    let bundleID = (plist["CFBundleIdentifier"] as? String) ?? "inconnu.\(nom)"
    let version = (plist["CFBundleShortVersionString"] as? String)
        ?? (plist["CFBundleVersion"] as? String) ?? "1.0"

    // Dossier de l'app : Payload/Nom.app/
    let dossierApp = String(entreePlist.nom.dropLast("Info.plist".count))

    // Noms d'icônes déclarés dans le plist
    var nomsIcones: [String] = []
    if let icones = plist["CFBundleIcons"] as? [String: Any],
       let primaire = icones["CFBundlePrimaryIcon"] as? [String: Any],
       let fichiers = primaire["CFBundleIconFiles"] as? [String] {
        nomsIcones += fichiers
    }
    if let fichiers = plist["CFBundleIconFiles"] as? [String] { nomsIcones += fichiers }
    if let fichier = plist["CFBundleIconFile"] as? String { nomsIcones.append(fichier) }
    nomsIcones += ["AppIcon60x60@3x", "AppIcon60x60@2x", "AppIcon76x76@2x~ipad",
                   "AppIcon83.5x83.5@2x~ipad", "Icon-180", "Icon-120", "Icon"]

    var candidates: [EntreeZip] = []
    for nomIcone in nomsIcones {
        let base = nomIcone.hasSuffix(".png") ? String(nomIcone.dropLast(4)) : nomIcone
        for suffixe in ["", "@3x", "@2x"] {
            let chemin = dossierApp + base + suffixe + ".png"
            if let e = entrees.first(where: { $0.nom == chemin }) { candidates.append(e) }
        }
    }
    if candidates.isEmpty {
        candidates = entrees.filter {
            $0.nom.hasPrefix(dossierApp) && $0.nom.lowercased().hasSuffix(".png")
                && $0.nom.lowercased().contains("icon")
                && !$0.nom.dropFirst(dossierApp.count).contains("/")
        }
    }

    var iconeBase64: String? = nil
    if let meilleure = candidates.max(by: { $0.tailleCompressee < $1.tailleCompressee }),
       let png = extraire(meilleure, de: d), let image = UIImage(data: png) {
        // Réduit à 180 px pour garder le stockage léger
        let cible = CGSize(width: 180, height: 180)
        let rendu = UIGraphicsImageRenderer(size: cible).image { _ in
            image.draw(in: CGRect(origin: .zero, size: cible))
        }
        if let reduit = rendu.pngData() { iconeBase64 = reduit.base64EncodedString() }
    }

    return InfoIPA(nom: nom, bundleID: bundleID, version: version, iconeBase64: iconeBase64)
}

// MARK: - Décompression DEFLATE (RFC 1951) en Swift pur

struct LecteurBits {
    let donnees: [UInt8]
    var pos = 0
    var bit = 0
    mutating func lire(_ n: Int) -> Int {
        var valeur = 0
        for i in 0..<n {
            guard pos < donnees.count else { return valeur }
            if (donnees[pos] >> bit) & 1 == 1 { valeur |= (1 << i) }
            bit += 1
            if bit == 8 { bit = 0; pos += 1 }
        }
        return valeur
    }
    mutating func alignerOctet() {
        if bit != 0 { bit = 0; pos += 1 }
    }
}

struct Huffman {
    var comptes = [Int](repeating: 0, count: 16)
    var symboles: [Int] = []
    init(longueurs: [Int]) {
        for l in longueurs where l > 0 { comptes[l] += 1 }
        var decalages = [Int](repeating: 0, count: 16)
        for i in 1..<16 { decalages[i] = decalages[i - 1] + comptes[i - 1] }
        symboles = [Int](repeating: 0, count: longueurs.filter { $0 > 0 }.count)
        for (symbole, l) in longueurs.enumerated() where l > 0 {
            symboles[decalages[l]] = symbole
            decalages[l] += 1
        }
    }
    func decoder(_ lecteur: inout LecteurBits) -> Int? {
        var code = 0, premier = 0, index = 0
        for longueur in 1...15 {
            code |= lecteur.lire(1)
            let compte = comptes[longueur]
            if code - premier < compte { return symboles[index + (code - premier)] }
            index += compte
            premier = (premier + compte) << 1
            code <<= 1
        }
        return nil
    }
}

func gonfler(_ donnees: [UInt8]) -> Data? {
    var lecteur = LecteurBits(donnees: donnees)
    var sortie: [UInt8] = []
    let longueursBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
                         35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258]
    let longueursExtra = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
                          3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0]
    let distancesBase = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
                         257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145,
                         8193, 12289, 16385, 24577]
    let distancesExtra = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
                          7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13]

    while true {
        let dernier = lecteur.lire(1) == 1
        let type = lecteur.lire(2)
        if type == 0 {
            lecteur.alignerOctet()
            guard lecteur.pos + 4 <= donnees.count else { return nil }
            let longueur = Int(donnees[lecteur.pos]) | (Int(donnees[lecteur.pos + 1]) << 8)
            lecteur.pos += 4
            guard lecteur.pos + longueur <= donnees.count else { return nil }
            sortie += donnees[lecteur.pos..<(lecteur.pos + longueur)]
            lecteur.pos += longueur
        } else if type == 1 || type == 2 {
            var longueursLit: [Int]
            var longueursDist: [Int]
            if type == 1 {
                longueursLit = [Int](repeating: 8, count: 144)
                    + [Int](repeating: 9, count: 112)
                    + [Int](repeating: 7, count: 24)
                    + [Int](repeating: 8, count: 8)
                longueursDist = [Int](repeating: 5, count: 32)
            } else {
                let hlit = lecteur.lire(5) + 257
                let hdist = lecteur.lire(5) + 1
                let hclen = lecteur.lire(4) + 4
                let ordre = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]
                var longueursCode = [Int](repeating: 0, count: 19)
                for i in 0..<hclen { longueursCode[ordre[i]] = lecteur.lire(3) }
                let huffmanCode = Huffman(longueurs: longueursCode)
                var toutes: [Int] = []
                while toutes.count < hlit + hdist {
                    guard let symbole = huffmanCode.decoder(&lecteur) else { return nil }
                    switch symbole {
                    case 0...15:
                        toutes.append(symbole)
                    case 16:
                        guard let precedent = toutes.last else { return nil }
                        toutes += [Int](repeating: precedent, count: 3 + lecteur.lire(2))
                    case 17:
                        toutes += [Int](repeating: 0, count: 3 + lecteur.lire(3))
                    case 18:
                        toutes += [Int](repeating: 0, count: 11 + lecteur.lire(7))
                    default:
                        return nil
                    }
                }
                longueursLit = Array(toutes.prefix(hlit))
                longueursDist = Array(toutes.dropFirst(hlit).prefix(hdist))
            }
            let huffmanLit = Huffman(longueurs: longueursLit)
            let huffmanDist = Huffman(longueurs: longueursDist)
            while true {
                guard let symbole = huffmanLit.decoder(&lecteur) else { return nil }
                if symbole == 256 { break }
                if symbole < 256 {
                    sortie.append(UInt8(symbole))
                } else {
                    let index = symbole - 257
                    guard index < longueursBase.count else { return nil }
                    let longueur = longueursBase[index] + lecteur.lire(longueursExtra[index])
                    guard let symboleDist = huffmanDist.decoder(&lecteur),
                          symboleDist < distancesBase.count else { return nil }
                    let distance = distancesBase[symboleDist] + lecteur.lire(distancesExtra[symboleDist])
                    guard distance <= sortie.count else { return nil }
                    var source = sortie.count - distance
                    for _ in 0..<longueur {
                        sortie.append(sortie[source])
                        source += 1
                    }
                }
                if sortie.count > 128 * 1024 * 1024 { return nil }
            }
        } else {
            return nil
        }
        if dernier { break }
    }
    return Data(sortie)
}

// MARK: - Interface IPA Installer

struct IPAInstallerView: View {
    @AppStorage("ipaInstalleesJSON") private var json = ""
    @State private var choisirFichier = false
    @State private var enCours = false
    @State private var progression = 0.0
    @State private var logs: [String] = []
    @State private var appEnCours: AppInstallee? = nil
    @State private var erreur: String? = nil

    private var installees: [AppInstallee] { appsInstallees(depuis: json) }

    private let exemples: [AppInstallee] = [
        AppInstallee(nom: "Dolphy", bundleID: "com.roby.dolphy", version: "5.0",
                     symbole: "fish.fill",
                     couleursRGB: [0.10, 0.55, 0.95, 0.05, 0.30, 0.75], tailleOctets: 425_000),
        AppInstallee(nom: "Neon Drift", bundleID: "com.roby.neondrift", version: "1.2",
                     symbole: "car.fill",
                     couleursRGB: [0.85, 0.15, 0.85, 0.15, 0.20, 0.85], tailleOctets: 8_400_000),
        AppInstallee(nom: "Subway Runner", bundleID: "com.roby.subwayrunner", version: "3.1",
                     symbole: "tram.fill",
                     couleursRGB: [0.95, 0.55, 0.10, 0.90, 0.25, 0.15], tailleOctets: 24_000_000),
    ]

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    HStack(spacing: 8) {
                        IconeAppV1(app: .installer, taille: 54)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("IPA Installer").font(.title3.weight(.bold))
                            Text("Installe des .ipa dans RobyOS").font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        BadgeSimulation()
                    }

                    Button {
                        choisirFichier = true
                    } label: {
                        Label("Importer un fichier .ipa", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(LinearGradient(colors: [.teal, .blue],
                                                       startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .disabled(enCours)

                    Text("Le fichier est lu pour de vrai : nom, version et icône sont extraits du .ipa. L'app s'installe dans RobyOS uniquement (simulation) — pour le vrai écran d'accueil iOS, ça reste SideStore.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    section(titre: "Bibliothèque d'exemples") {
                        ForEach(exemples) { exemple in
                            ligneApp(exemple, actionTitre: installees.contains(exemple) ? "Installée ✓" : "Installer") {
                                installer(exemple)
                            }
                        }
                    }

                    section(titre: "Installées dans RobyOS (\(installees.count))") {
                        if installees.isEmpty {
                            Text("Aucune app installée pour l'instant. Importe un .ipa ou essaie un exemple !")
                                .font(.subheadline).foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        ForEach(installees) { app in
                            ligneApp(app, actionTitre: "Supprimer", destructif: true) {
                                var liste = installees
                                liste.removeAll { $0.bundleID == app.bundleID }
                                json = jsonAppsInstallees(liste)
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            }
                        }
                    }

                    if let erreur {
                        Text(erreur)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.red)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .padding(18)
                .padding(.bottom, 44)
            }

            if enCours, let app = appEnCours {
                ecranInstallation(app)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    .zIndex(2)
            }
        }
        .fileImporter(isPresented: $choisirFichier,
                      allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data, .data],
                      allowsMultipleSelection: false) { resultat in
            traiterImport(resultat)
        }
    }

    @ViewBuilder
    private func section<Contenu: View>(titre: String, @ViewBuilder contenu: () -> Contenu) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titre).font(.headline)
            contenu()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func ligneApp(_ app: AppInstallee, actionTitre: String,
                          destructif: Bool = false, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            IconeInstallee(app: app, taille: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.nom).font(.headline).lineLimit(1)
                Text("v\(app.version) · \(app.bundleID)")
                    .font(.caption).foregroundColor(.secondary).lineLimit(1)
                if app.tailleOctets > 0 {
                    Text(ByteCountFormatter.string(fromByteCount: Int64(app.tailleOctets), countStyle: .file))
                        .font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button(actionTitre, action: action)
                .font(.subheadline.weight(.bold))
                .foregroundColor(destructif ? .red : .white)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(destructif ? Color.red.opacity(0.12) : Color.blue)
                .clipShape(Capsule())
                .disabled(enCours)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func ecranInstallation(_ app: AppInstallee) -> some View {
        ZStack {
            Color.black.opacity(0.82).ignoresSafeArea()
            VStack(spacing: 16) {
                IconeInstallee(app: app, taille: 96)
                    .scaleEffect(1 + progression * 0.08)
                Text("Installation de \(app.nom)…")
                    .font(.title3.weight(.bold)).foregroundColor(.white)
                ProgressView(value: progression)
                    .tint(.teal)
                    .padding(.horizontal, 36)
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(logs.enumerated()), id: \.offset) { _, ligne in
                        Text(ligne)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.green.opacity(0.9))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 36)
                BadgeSimulation()
            }
        }
    }

    private func traiterImport(_ resultat: Result<[URL], Error>) {
        erreur = nil
        switch resultat {
        case .failure(let e):
            erreur = e.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            let acces = url.startAccessingSecurityScopedResource()
            defer { if acces { url.stopAccessingSecurityScopedResource() } }
            do {
                let donnees = try Data(contentsOf: url)
                let info = try analyserIPA(donnees)
                let app = AppInstallee(nom: info.nom, bundleID: info.bundleID,
                                       version: info.version,
                                       iconeBase64: info.iconeBase64,
                                       tailleOctets: donnees.count)
                installer(app)
            } catch {
                erreur = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            }
        }
    }

    private func installer(_ app: AppInstallee) {
        guard !enCours else { return }
        erreur = nil
        appEnCours = app
        logs = []
        progression = 0
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { enCours = true }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        SonsRobyOS.jouer(.installation)

        let etapes = [
            "Lecture du package \(app.bundleID)…",
            "Vérification de Payload/\(app.nom).app…",
            "Signature simulée (certificat RobyOS)…",
            "Copie dans le bac à sable RobyOS…",
            "Enregistrement sur l'écran d'accueil…",
            "Terminé ✓ \(app.nom) v\(app.version) installée dans RobyOS",
        ]
        Task { @MainActor in
            for (i, etape) in etapes.enumerated() {
                try? await Task.sleep(nanoseconds: 520_000_000)
                withAnimation(.easeInOut(duration: 0.35)) {
                    logs.append(etape)
                    progression = Double(i + 1) / Double(etapes.count)
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            var liste = installees
            liste.removeAll { $0.bundleID == app.bundleID }
            liste.append(app)
            json = jsonAppsInstallees(liste)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            SonsRobyOS.jouer(.succes)
            try? await Task.sleep(nanoseconds: 650_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                enCours = false
                appEnCours = nil
            }
        }
    }
}

// MARK: - Écran d'une app installée (simulé, élégant)

struct VueAppInstallee: View {
    var app: AppInstallee
    var fermer: () -> Void
    @State private var pulse = false

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(red: 0.05, green: 0.10, blue: 0.28),
                                    Color(red: 0.25, green: 0.10, blue: 0.50),
                                    Color(red: 0.05, green: 0.45, blue: 0.55)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                IconeInstallee(app: app, taille: 128)
                    .scaleEffect(pulse ? 1.05 : 1.0)
                    .shadow(color: .cyan.opacity(0.55), radius: 28)
                Text(app.nom)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Version \(app.version)")
                    .font(.headline).foregroundColor(.white.opacity(0.85))
                Text(app.bundleID)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
                BadgeSimulation()
                Text("Cette app est installée dans RobyOS (simulation) : son vrai code ne peut pas tourner ici. Pour l'installer pour de vrai sur ton iPhone, utilise SideStore.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Spacer()
                Button(action: fermer) {
                    Capsule().fill(Color.white.opacity(0.9))
                        .frame(width: 150, height: 6)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}
