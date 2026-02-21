import Foundation

/// Протокол для всех предметов в игре.
/// Каждый предмет должен иметь уникальное имя для идентификации.
protocol Item {
    var name: String { get }
}

// MARK: - Игровые предметы

/// Ключ — необходим для открытия сундука.
struct Key: Item {
    let name = "key"
}

/// Сундук — цель игры, открывается ключом.
struct Chest: Item {
    let name = "chest"
}

/// Факел — освещает тёмные комнаты.
struct Torchlight: Item {
    let name = "torchlight"
}

/// Еда — восстанавливает энергию (шаги) при употреблении.
struct Food: Item, Edible {
    let name: String
    let energy: Int
    
    /// Доступные виды еды с их энергетической ценностью.
    static let avaliableFoods: [String: Int] = [
        "Apple": 2,
        "Bread": 5,
        "Chocolate": 7,
        "Borsch": 10
        ]
    
    /// Создаёт случайный вид еды из доступных.
    static func randomFood() -> Food {
        let randomName = avaliableFoods.keys.randomElement() ?? "food"
        let energy = avaliableFoods[randomName] ?? 10
        return Food(name: randomName, energy: energy)
    }
    
}

/// Золото — валюта, добавляется к счёту игрока при подборе.
struct Gold: Item {
    let name = "gold"
    let amount: Int
    
    init(amount: Int) {
        self.amount = amount
    }
}
