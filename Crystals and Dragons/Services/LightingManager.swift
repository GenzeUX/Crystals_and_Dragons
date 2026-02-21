import Foundation

/// Протокол для управления освещением в комнатах.
/// Позволяет проверить, может ли игрок видеть в данной комнате.
protocol LightingManaging {
    
    /// Проверяет, освещена ли комната для игрока.
    /// - Parameters:
    ///   - room: Проверяемая комната.
    ///   - player: Игрок (для проверки наличия факела в инвентаре).
    /// - Returns: true, если комната освещена (не тёмная, либо есть факел).
    func isRoomLit(_ room: Room, player: PlayerProtocol) -> Bool
}

/// Менеджер освещения, реализующий правила:
/// - Обычные комнаты всегда освещены
/// - Тёмные комнаты освещены, если в них есть факел или у игрока есть факел
class LightingManager: LightingManaging {
    
    /// Проверяет освещённость комнаты с учётом инвентаря игрока.
    func isRoomLit(_ room: Room, player: PlayerProtocol) -> Bool {
        
        // Если комната не тёмная — всегда видно
        guard room.isDark else { return true }
        
        // Для тёмной комнаты проверяем наличие факела
        let hasTorchInRoom = room.hasItem(ofType: Torchlight.self)
        let hasTorchInInventory = player.hasItem(ofType: Torchlight.self)
        
        // Достаточно факела либо в комнате, либо в инвентаре
        return hasTorchInInventory || hasTorchInRoom
    }
}
