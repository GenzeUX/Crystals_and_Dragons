import Foundation

/// Протокол для описания комнаты.
/// Позволяет получить текстовое представление комнаты с учётом освещения и инвентаря игрока.
protocol RoomDescribing {
    
    /// Возвращает текстовое описание комнаты.
    /// - Parameters:
    ///   - room: Описываемая комната.
    ///   - player: Игрок (для отображения шагов и золота).
    ///   - lightingManager: Менеджер освещения (проверка видимости).
    /// - Returns: Отформатированное описание комнаты.
    func describe(room: Room, player: PlayerProtocol, lightingManager: LightingManaging) -> String
}

// MARK: - Класс

/// Реализация описателя комнат.
/// Формирует описание текущего состояния комнаты.
final class RoomDescriber: RoomDescribing {
    
    func describe(room: Room, player: PlayerProtocol, lightingManager: LightingManaging) -> String {
        
        // Если в комнате темно и нет света — специальное сообщение
        guard lightingManager.isRoomLit(room, player: player) else {
            return darkRoomDescription(for: player)
        }
        
        // Формируем описание освещённой комнаты
        return litRoomDescription(for: room, player: player)
    }
    
    // MARK: - Приватные методы
    
    /// Возвращает описание для тёмной комнаты.
    private func darkRoomDescription(for player: PlayerProtocol) -> String {
        return """
        Can't see anything in this dark place... I need a torch...
        Steps left: [\(player.stepsLeft)]
        """
    }
    
    /// Возвращает описание для освещённой комнаты.
    private func litRoomDescription(for room: Room, player: PlayerProtocol) -> String {
        let doorsList = formatDoors(room.doors)
        let itemsList = formatItems(room.items)
        
        return """
        You are in the room [\(room.x),\(room.y)]. \
        There are \(room.doors.count) doors: \(doorsList). \
        Items in the room: \(itemsList).
        Steps left: [\(player.stepsLeft)], Gold: \(player.gold).
        """
    }
    
    /// Форматирует список дверей в строку.
    private func formatDoors(_ doors: [Direction: Room]) -> String {
        return doors.keys
            .map { $0.rawValue }
            .sorted()
            .joined(separator: ", ")
    }
    
    /// Форматирует список предметов в строку.
    private func formatItems(_ items: [Item]) -> String {
        return items.map { item in
            if let gold = item as? Gold {
                return "gold (\(gold.amount) coins)"
            }
            return item.name
        }
        .joined(separator: ", ")
    }
}
