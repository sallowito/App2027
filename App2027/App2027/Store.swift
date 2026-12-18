import SwiftUI
import Combine

@MainActor
class AppStore: ObservableObject {
    @Published var data: AppStateData {
        didSet { save() }
    }
    @Published var toastMessage: String? = nil

    private let saveKey = "app2027_ios_v1"

    init() {
        if let saved = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(AppStateData.self, from: saved) {
            self.data = decoded
        } else {
            self.data = AppStateData()
        }
    }

    var completedGoalsCount: Int {
        data.goals.filter { $0.completed }.count
    }

    var evolutionStage: EvolutionStage {
        EvolutionStage.forCompletedGoals(completedGoalsCount)
    }

    var activeWallpaperTheme: WallpaperTheme {
        AppCatalog.wallpapers.first { $0.id == data.activeWallpaper } ?? AppCatalog.wallpapers[0]
    }

    // MARK: - Guardado local
    func save() {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    func showToast(_ msg: String) {
        toastMessage = msg
        Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if toastMessage == msg { toastMessage = nil }
        }
    }

    // MARK: - Retos
    func addEntry(goalId: String, label: String, meta: String = "", amount: Double = 1) {
        guard let idx = data.goals.firstIndex(where: { $0.id == goalId }) else { return }
        data.goals[idx].entries.append(GoalEntry(label: label, meta: meta, amount: amount))
        if !data.goals[idx].completed && data.goals[idx].progressValue >= data.goals[idx].target {
            data.goals[idx].completed = true
            data.coins += 150
            showToast("¡Reto completado! +150 ✨")
        }
    }

    func deleteEntry(goalId: String, entryId: UUID) {
        guard let idx = data.goals.firstIndex(where: { $0.id == goalId }) else { return }
        data.goals[idx].entries.removeAll { $0.id == entryId }
        if data.goals[idx].progressValue < data.goals[idx].target {
            data.goals[idx].completed = false
        }
    }

    // MARK: - Tienda (Sobres, Ropa, Fondos)
    func buyOutfit(_ item: OutfitItem) {
        guard !data.ownedOutfits.contains(item.id) else { return }
        guard data.coins >= item.price else {
            showToast("No tienes suficientes ✨")
            return
        }
        data.coins -= item.price
        data.ownedOutfits.append(item.id)
        showToast("Comprado: \(item.name)")
    }

    func toggleEquip(_ item: OutfitItem) {
        if item.slot == .accessory {
            guard evolutionStage.canWearAccessories else {
                showToast("Evoluciona a Mapache Bebé (3 retos)")
                return
            }
            data.equippedAccessory = (data.equippedAccessory == item.id) ? nil : item.id
        } else {
            guard evolutionStage.canWearClothes else {
                showToast("Evoluciona a Mapache Adulto (12 retos)")
                return
            }
            data.equippedOutfit = (data.equippedOutfit == item.id) ? nil : item.id
        }
    }

    func buyOrApplyWallpaper(_ wp: WallpaperTheme) {
        if data.ownedWallpapers.contains(wp.id) {
            data.activeWallpaper = wp.id
            showToast("Fondo actualizado")
            return
        }
        guard data.coins >= wp.price else {
            showToast("No tienes suficientes ✨")
            return
        }
        data.coins -= wp.price
        data.ownedWallpapers.append(wp.id)
        data.activeWallpaper = wp.id
        showToast("Fondo desbloqueado: \(wp.name)")
    }

    // MARK: - Copia de seguridad JSON
    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        guard let encoded = try? encoder.encode(data),
              let json = String(data: encoded, encoding: .utf8) else { return "{}" }
        return json
    }

    func importJSON(_ json: String) -> Bool {
        guard let raw = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(AppStateData.self, from: raw) else {
            return false
        }
        data = decoded
        showToast("Copia restaurada")
        return true
    }
}
