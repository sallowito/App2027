import SwiftUI

// MARK: - Tipos de seguimiento de retos
enum GoalType: String, Codable, CaseIterable {
    case progressLog = "progress_log"
    case book = "book"
    case movieCountry = "movie_country"
    case entryPhoto = "entry_photo"
    case singlePhoto = "single_photo"
}

struct GoalEntry: Identifiable, Codable {
    var id = UUID()
    var label: String
    var meta: String = ""
    var amount: Double = 1
    var date: Date = Date()
}

struct Goal: Identifiable, Codable {
    var id: String
    var title: String
    var type: GoalType
    var target: Double
    var unit: String
    var reward: Int = 150
    var entries: [GoalEntry] = []
    var completed: Bool = false

    var progressValue: Double {
        if type == .progressLog {
            return entries.reduce(0) { $0 + $1.amount }
        }
        return Double(entries.count)
    }

    var progressRatio: Double {
        guard target > 0 else { return 0 }
        return min(1.0, progressValue / target)
    }
}

// MARK: - Cartas históricas y rarezas
enum CardRarity: String, Codable {
    case comun = "Común"
    case rara = "Rara"
    case epica = "Épica"
    case legendaria = "Legendaria"

    var color: Color {
        switch self {
        case .comun: return .teal
        case .rara: return .blue
        case .epica: return .purple
        case .legendaria: return .yellow
        }
    }
}

struct HistoricalCard: Identifiable, Codable {
    let id: String
    let name: String
    let era: String
    let rarity: CardRarity
    let bio: String
    let imageName: String // Para tu JPG/PNG definitivo en Assets.xcassets
}

// MARK: - Tienda: Ropa, Accesorios y Fondos
enum OutfitSlot: String, Codable {
    case accessory
    case top
}

struct OutfitItem: Identifiable, Codable {
    let id: String
    let name: String
    let slot: OutfitSlot
    let price: Int
    let imageName: String // Ej: "shirt_hoodie" en Assets.xcassets
    let desc: String
}

struct WallpaperTheme: Identifiable, Codable {
    let id: String
    let name: String
    let price: Int
    let desc: String

    var gradient: LinearGradient {
        switch id {
        case "wp-sunset":
            return LinearGradient(colors: [Color(red: 0.30, green: 0.11, blue: 0.58), Color(red: 0.96, green: 0.25, blue: 0.37), Color(red: 0.98, green: 0.57, blue: 0.24)], startPoint: .bottomLeading, endPoint: .topTrailing)
        case "wp-forest":
            return LinearGradient(colors: [Color(red: 0.06, green: 0.09, blue: 0.16), Color(red: 0.01, green: 0.52, blue: 0.78), Color(red: 0.06, green: 0.73, blue: 0.51)], startPoint: .bottomLeading, endPoint: .topTrailing)
        case "wp-sorbet":
            return LinearGradient(colors: [Color(red: 0.22, green: 0.74, blue: 0.97), Color(red: 0.66, green: 0.33, blue: 0.97), Color(red: 0.96, green: 0.45, blue: 0.71)], startPoint: .bottomLeading, endPoint: .topTrailing)
        case "wp-obsidian":
            return LinearGradient(colors: [Color(red: 0.01, green: 0.02, blue: 0.09), Color(red: 0.12, green: 0.11, blue: 0.29), Color(red: 0.20, green: 0.25, blue: 0.33)], startPoint: .bottomLeading, endPoint: .topTrailing)
        default: // Aurora Cósmica
            return LinearGradient(colors: [Color(red: 0.06, green: 0.05, blue: 0.22), Color(red: 0.42, green: 0.13, blue: 0.85), Color(red: 0.00, green: 0.85, blue: 0.81)], startPoint: .bottomLeading, endPoint: .topTrailing)
        }
    }
}

// MARK: - Evolución del Mapache
enum EvolutionStage: String {
    case egg = "Huevo Cósmico"
    case baby = "Mapache Bebé"
    case adult = "Mapache Adulto"

    var assetName: String {
        switch self {
        case .egg: return "mapache_huevo"
        case .baby: return "mapache_bebe"
        case .adult: return "mapache_adulto"
        }
    }

    var canWearAccessories: Bool { self != .egg }
    var canWearClothes: Bool { self == .adult }

    static func forCompletedGoals(_ count: Int) -> EvolutionStage {
        if count >= 12 { return .adult }
        if count >= 3 { return .baby }
        return .egg
    }
}

// MARK: - Estado global guardable en JSON
struct AppStateData: Codable {
    var coins: Int = 0
    var goals: [Goal] = AppCatalog.defaultGoals
    var cards: [String] = []
    var duplicates: [String: Int] = [:]
    var ownedWallpapers: [String] = ["wp-aurora"]
    var activeWallpaper: String = "wp-aurora"
    var ownedOutfits: [String] = []
    var equippedOutfit: String? = nil
    var equippedAccessory: String? = nil
    var claimedAchievements: [String] = []
    var unlockedTitles: [String] = []
    var equippedTitle: String? = nil
}

// MARK: - Catálogo estático
enum AppCatalog {
    static let wallpapers: [WallpaperTheme] = [
        WallpaperTheme(id: "wp-aurora", name: "Aurora Cósmica", price: 0, desc: "Violeta eléctrico y cian"),
        WallpaperTheme(id: "wp-sunset", name: "Atardecer Cálido", price: 150, desc: "Naranja, coral y púrpura"),
        WallpaperTheme(id: "wp-forest", name: "Bosque y Marina", price: 150, desc: "Verde esmeralda y océano"),
        WallpaperTheme(id: "wp-sorbet", name: "Sorbete Eléctrico", price: 200, desc: "Rosa, lila y azul cielo"),
        WallpaperTheme(id: "wp-obsidian", name: "Obsidiana Nocturna", price: 250, desc: "Elegancia oscura")
    ]

    static let outfits: [OutfitItem] = [
        OutfitItem(id: "acc_glasses", name: "Gafas Cósmicas", slot: .accessory, price: 120, imageName: "acc_glasses", desc: "Accesorio (desde Bebé)"),
        OutfitItem(id: "acc_cap", name: "Gorra Aurora", slot: .accessory, price: 140, imageName: "acc_cap", desc: "Accesorio (desde Bebé)"),
        OutfitItem(id: "shirt_white", name: "Básica Blanca", slot: .top, price: 100, imageName: "shirt_white", desc: "Camiseta (Adulto)"),
        OutfitItem(id: "shirt_green", name: "Gráfica Verde", slot: .top, price: 150, imageName: "shirt_green", desc: "Camiseta huella (Adulto)"),
        OutfitItem(id: "shirt_stripes", name: "Rayas", slot: .top, price: 150, imageName: "shirt_stripes", desc: "Marinera azul (Adulto)"),
        OutfitItem(id: "shirt_hoodie", name: "Sudadera / Hoodie", slot: .top, price: 220, imageName: "shirt_hoodie", desc: "Amarilla cálida (Adulto)"),
        OutfitItem(id: "shirt_baseball", name: "Béisbol", slot: .top, price: 180, imageName: "shirt_baseball", desc: "Mangas rojas (Adulto)"),
        OutfitItem(id: "shirt_explorer", name: "Explorador", slot: .top, price: 240, imageName: "shirt_explorer", desc: "Camisa safari (Adulto)")
    ]

    static let defaultGoals: [Goal] = [
        Goal(id: "g1", title: "Correr 300 km en todo el año", type: .progressLog, target: 300, unit: "km"),
        Goal(id: "g2", title: "Ir 200 días al gimnasio", type: .progressLog, target: 200, unit: "días"),
        Goal(id: "g3", title: "Hacer 300 km en bici en todo el año", type: .progressLog, target: 300, unit: "km"),
        Goal(id: "g4", title: "Nadar 5 km acumulados en el año", type: .progressLog, target: 5, unit: "km"),
        Goal(id: "g5", title: "Leer 12 libros en todo el año", type: .book, target: 12, unit: "libros"),
        Goal(id: "g6", title: "Ver una película de 50 países distintos", type: .movieCountry, target: 50, unit: "países"),
        Goal(id: "g7", title: "Ir a 12 museos", type: .entryPhoto, target: 12, unit: "museos"),
        Goal(id: "g8", title: "Ir a 5 obras de teatro", type: .entryPhoto, target: 5, unit: "obras"),
        Goal(id: "g9", title: "Aprender a hacer malabares con 3 pelotas", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g10", title: "Aprender a tocar una canción completa en un instrumento", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g11", title: "Terminar de escribir mi libro", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g12", title: "Hacer un juego de mesa casero", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g13", title: "Hacer un cortometraje", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g14", title: "Pintar un cuadro", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g15", title: "Sacar mi propia canción", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g16", title: "Aprender a cocinar 10 platos nuevos desde cero", type: .entryPhoto, target: 10, unit: "platos"),
        Goal(id: "g17", title: "Probar 15 frutas, verduras o ingredientes nuevos", type: .entryPhoto, target: 15, unit: "ingredientes"),
        Goal(id: "g18", title: "Ir a una tarde de pesca y conseguir una captura", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g19", title: "Dormir una noche bajo las estrellas", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g20", title: "Despertarse a ver un amanecer desde cero", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g21", title: "Montar al menos una vez en avión", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g22", title: "Ver una cascada natural en persona", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g23", title: "Hacer 20 horas de voluntariado", type: .progressLog, target: 20, unit: "horas"),
        Goal(id: "g24", title: "Entrar de público a un programa en directo", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g25", title: "Organizar un evento (cena internacional)", type: .singlePhoto, target: 1, unit: "reto"),
        Goal(id: "g26", title: "Hacer 52 días de \"gasto cero\"", type: .progressLog, target: 52, unit: "días")
    ]
}
