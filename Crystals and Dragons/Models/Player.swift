import Foundation

/// Протокол, описывающий игрока.
protocol PlayerProtocol: AnyObject {
    
    // MARK: - Свойства протокола
    
    /// Оставшееся количество шагов.
    var stepsLeft: Int { get }
    
    /// Максимальное количество шагов
    var maxSteps: Int { get }
    
    /// Текущая комната, в которой находится игрок
    var currentRoom: Room { get set }
    
    /// Количество золота у игрока
    var gold: Int { get }
    
    // MARK: - Методы протокола
    
    /// Уменьшить количество шагов на 1 (стандартное перемещение).
    func decreaseSteps()
    
    /// Уменьшить количество шагов на указанную величину.
    func decreaseSteps(by amount: Int)
    
    /// Увеличить количество шагов.
    func addSteps(_ amount: Int)
    
    /// Проверка, жив ли игрок.
    func isAlive() -> Bool
    
    /// Добавить предмет в инвентарь.
    func addItemToInventory(_ item: Item)
    
    /// Удалить предмет из инвентаря по имени.
    func removeItem(named name: String) -> Item?
    
    /// Проверить наличие предмета определённого типа в инвентаре.
    /// - Parameter type: Тип предмета (например, Key.self).
    /// - Returns: true, если предмет есть.
    func hasItem<T: Item>(ofType type: T.Type) -> Bool
    
    /// Съесть съедобный предмет.
    /// - Parameter name: Имя предмета.
    /// - Returns: Количество полученной энергии или nil, если предмет не съедобен.
    func consumeEdible(named name: String) -> Int?
    
    /// Добавить золото игроку.
    /// - Parameter amount: Количество монет.
    func addGold(_ amount: Int)
}

final class Player: PlayerProtocol {
    
    // MARK: - Свойства класса
    
    var stepsLeft: Int
    var currentRoom: Room
    let maxSteps: Int
    
    /// Инвентарь игрока
    private let inventory = Inventory()
    
    /// Текущее количество золота.
    private(set) var gold: Int = 0
    
    // MARK: Инициализатор
    
    init(startRoom: Room, maxSteps: Int) {
        self.currentRoom = startRoom
        self.maxSteps = maxSteps
        self.stepsLeft = maxSteps
    }
    
    // MARK: - Методы класса
    
    func decreaseSteps() {
        decreaseSteps(by: 1)
    }
    
    func decreaseSteps(by amount: Int = 1) {
        stepsLeft -= amount
        if stepsLeft < 0 { stepsLeft = 0 }
    }
    
    func addSteps(_ amount: Int) {
        stepsLeft += amount
    }
    
    func isAlive() -> Bool {
        return stepsLeft > 0
    }
    
    func addItemToInventory(_ item: Item) {
        inventory.add(item)
    }
    
    func removeItem(named name: String) -> Item? {
        return inventory.remove(named: name)
    }
    
    func hasItem<T: Item>(ofType type: T.Type) -> Bool {
        return inventory.hasItem(ofType: type)
    }
    
    func consumeEdible(named name: String) -> Int? {
        return inventory.consumeEdible(named: name)
    }
    
    func addGold(_ amount: Int) {
        gold += amount
    }
}
