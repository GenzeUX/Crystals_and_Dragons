import Foundation

/// Инвентарь игрока.
/// Хранит предметы и предоставляет методы для управления инвентарем.
final class Inventory {
    
    // MARK: - Свойства
    
    /// Список предметов в инвентаре.
     /// Только для чтения извне, изменяется через методы класса.
    private(set) var items: [Item] = []
    
    // MARK: - Публичные методы
    
    /// Добавить предмет в инвентарь.
     /// - Parameter item: Предмет для добавления.
    func add(_ item: Item) {
        items.append(item)
    }
    
    /// Удалить предмет по имени.
    /// - Parameter name: Имя предмета (регистр не учитывается).
    /// - Returns: Удалённый предмет или nil, если предмет не найден.
    func remove(named name: String) -> Item? {
        guard let index = items.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) else {
            return nil
        }
        return items.remove(at: index)
    }
    
    /// Проверить наличие предмета определённого типа.
    /// - Parameter type: Тип предмета (например, Key.self).
    /// - Returns: true, если предмет есть в инвентаре.
    func hasItem<T: Item>(ofType type: T.Type) -> Bool {
        return items.contains(where: { $0 is T })
    }
    
    /// Съесть съедобный предмет.
    /// - Parameter name: Имя предмета.
    /// - Returns: Количество полученной энергии, или nil если предмет не съедобен или не найден.
    func consumeEdible(named name: String) -> Int? {
        guard let index = items.firstIndex(where: { $0.name.lowercased() == name.lowercased() }),
              let edible = items[index] as? Edible else {
            return nil
        }
        items.remove(at: index)
        return edible.energy
    }
}
