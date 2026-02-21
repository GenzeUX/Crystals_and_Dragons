import Foundation

/// Комната в лабиринте.
/// Содержит координаты, двери в соседние комнаты, предметы и состояние.
class Room: Hashable {
    
    // MARK: - Свойства
    
    /// Координата X в сетке комнат.
    let x: Int
    
    /// Координата Y в сетке комнат.
    let y: Int
    
    /// Двери в соседние комнаты.
    /// Ключ — направление, значение — комната, в которую ведёт дверь.
    var doors: [Direction: Room] = [:]
    
    /// Предметы, находящиеся в комнате.
    var items: [Item] = []
    
    /// Является ли комната тёмной (требуется источник света).
    var isDark = false
    
    /// Есть ли в комнате монстр (для будущего расширения).
    var isMonster = false
    
    // MARK: - Инициализатор
    
    init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
    
    // MARK: - Публичные методы
    
    /// Удалить предмет из комнаты по имени.
    /// - Parameter name: Имя предмета (регистр не учитывается, сделано для уменьшения цены ошибки пользователя).
    /// - Returns: Удалённый предмет или nil, если предмет не найден.
    func removeItem(named name: String) -> Item? {
        guard let index = items.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) else {
            return nil
        }
        return items.remove(at: index)
    }
    
    /// Добавить предмет в комнату.
    /// - Parameter item: Предмет для добавления.
    func addItem(_ item: Item) {
        items.append(item)
    }
    
    /// Проверить наличие предмета определённого типа в комнате.
    /// - Parameter type: Тип предмета (например, Key.self).
    /// - Returns: true, если предмет есть в комнате.
    func hasItem<T: Item>(ofType type: T.Type) -> Bool {
        return items.contains(where: { $0 is T })
    }
    
    /// Сравнение комнат по ссылке (идентичности объекта).
    static func == (lhs: Room, rhs: Room) -> Bool {
        return lhs === rhs // Сравнение по ссылке
    }
    
    /// Хэш-функция, использующая уникальный идентификатор объекта.
    func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}
