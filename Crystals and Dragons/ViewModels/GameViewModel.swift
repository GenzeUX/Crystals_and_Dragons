import Foundation

/// ViewModel главного экрана игры.
/// Управляет логикой игрового процесса, обрабатывает команды пользователя и обновляет состояние.
final class GameViewModel {
    
    // MARK: - Публичные свойства
    
    /// Флаг окончания игры.
    var isGameOver: Bool { gameState.isGameOver }
    
    /// Флаг победы.
    var isVictory: Bool { gameState.isVictory }
    
    // MARK: - Приватные свойства
    
    /// Игрок.
    private let player: PlayerProtocol
    
    /// Сетка комнат.
    private let grid: [[Room?]]
    
    /// Стартовая комната.
    private let startRoom: Room
    
    /// Комната с ключом.
    private let keyRoom: Room
    
    /// Комната с сундуком.
    private let chestRoom: Room
    
    /// Менеджер освещения.
    private let lightingManager: LightingManaging
    
    /// Описатель комнат.
    private let roomDescriber: RoomDescribing
    
    /// Состояние игры.
    private let gameState: GameState
    
    /// Карта соответствия команд направлениям.
    private let directionMap: [String: Direction] = [
        "n": .north,
        "s": .south,
        "w": .west,
        "e": .east
    ]
    
    // MARK: - Инициализатор
    
    /// Создаёт ViewModel с заданными параметрами мира.
    init(
        grid: [[Room?]],
        startRoom: Room,
        keyRoom: Room,
        chestRoom: Room,
        maxSteps: Int,
        lightingManager: LightingManaging = LightingManager(),
        roomDescriber: RoomDescribing = RoomDescriber(),
        gameState: GameState = GameState()
    ) {
        self.grid = grid
        self.startRoom = startRoom
        self.keyRoom = keyRoom
        self.chestRoom = chestRoom
        self.player = Player(startRoom: startRoom, maxSteps: maxSteps)
        self.lightingManager = lightingManager
        self.roomDescriber = roomDescriber
        self.gameState = gameState
    }
    
    // MARK: - Приватные методы
    
    /// Проверяет, активна ли игра (не закончена и не выиграна).
    /// - Returns: Сообщение об ошибке, если игра завершена, иначе nil.
    private func isGameActive() -> String? {
        guard !gameState.isGameOver && !gameState.isVictory else {
            return GameError.gameAlreadyOver.message
        }
        return nil
    }
    
    /// Проверяет, не умер ли игрок (кончились шаги).
    /// - Returns: Сообщение о смерти или nil.
    private func checkForDeath() -> String? {
        guard !player.isAlive() else { return nil }
        gameState.setGameOver()
        return "\nYou died of hunger in the dark dungeon..."
    }
    
    /// Проверяет, достаточно ли света в текущей комнате для действий.
    private func canActInCurrentRoom() -> Bool {
        return lightingManager.isRoomLit(player.currentRoom, player: player)
    }
    
    // MARK: - Описатель комнаты
    
    /// Возвращает описание текущей комнаты.
    func describeCurrentRoom() -> String {
        return roomDescriber.describe(
            room: player.currentRoom,
            player: player,
            lightingManager: lightingManager
        )
    }
    
    // MARK: - Передвижение
    
    /// Перемещает игрока в указанном направлении.
    func move(_ direction: Direction) -> String {
        if let error = isGameActive() { return error }
        
        guard let nextRoom = player.currentRoom.doors[direction] else {
            return GameError.cannotGoThatWay.message
        }
        
        player.currentRoom = nextRoom
        player.decreaseSteps()
        
        if let deathMessage = checkForDeath() {
            return deathMessage
        }
        
        return describeCurrentRoom()
    }
    
    // MARK: - Взаимодействие с предметами
    
    /// Подбирает предмет из текущей комнаты.
    func getItem(named itemName: String) -> String {
        if let error = isGameActive() { return error }
        guard canActInCurrentRoom() else { return GameError.tooDark.message }
        
        let room = player.currentRoom
        
        guard let index = room.items.firstIndex(where: {
            $0.name.lowercased() == itemName.lowercased()
        }) else {
            return "There is no \(itemName) here."
        }
        
        let item = room.items[index]
        
        // Сундук нельзя поднять
        if item is Chest {
            return "You can't take the chest. Try to open it if you have key."
        }
        
        // Золото добавляется к счёту, а не в инвентарь
        if let gold = item as? Gold {
            player.addGold(gold.amount)
            room.items.remove(at: index)
            return "You pick up \(gold.amount) gold coins. Total gold: \(player.gold)."
        }
        
        // Обычные предметы кладутся в инвентарь
        let removedItem = room.items.remove(at: index)
        player.addItemToInventory(removedItem)
        return "You take the \(removedItem.name).\n" + describeCurrentRoom()
    }
    
    /// Выбрасывает предмет из инвентаря в текущую комнату.
    func dropItem(named itemName: String) -> String {
        if let error = isGameActive() { return error }
        guard canActInCurrentRoom() else { return GameError.tooDark.message }
        
        guard let item = player.removeItem(named: itemName) else {
            return "You don't have \(itemName)."
        }
        
        player.currentRoom.items.append(item)
        return "You drop the \(item.name).\n" + describeCurrentRoom()
    }
    
    // MARK: - Съесть еду из инвентаря
    
    /// Съедает съедобный предмет из инвентаря.
    func eatItem(named itemName: String) -> String {
        if let error = isGameActive() { return error }
        guard canActInCurrentRoom() else { return GameError.tooDark.message }
        
        guard let energy = player.consumeEdible(named: itemName) else {
            return "You don't have any \(itemName) to eat, or it's not edible."
        }
        
        player.addSteps(energy)
        return "You eat the \(itemName). You gain \(energy) steps.\nSteps left: [\(player.stepsLeft)]"
    }
    
    // MARK: - Взаимодействие с сундуком
    
    /// Открывает сундук (победа).
    func openChest() -> String {
        if let error = isGameActive() { return error }
        guard canActInCurrentRoom() else { return GameError.tooDark.message }
        
        let room = player.currentRoom
        
        guard room.hasItem(ofType: Chest.self) else {
            return GameError.noChestHere.message
        }
        
        guard player.hasItem(ofType: Key.self) else {
            return GameError.noKey.message
        }
        
        gameState.setVictory()
        return "You find the Holy Grail! Congratulations, you win!"
    }
    
    // MARK: - Обработка команд
    
    /// Преобразует строковую команду в направление.
    func directionFromCommand(_ command: String) -> Direction? {
        return directionMap[command]
    }
    
    /// Обрабатывает введённую пользователем команду.
    func processCommand(_ input: String) -> String {
        
        // 1. Очистка ввода
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: " ", maxSplits: 1).map(String.init)
        
        guard let command = parts.first?.lowercased() else {
            return "Please enter a command."
        }
        
        // Обработка команд
        switch command {
        case "n", "s", "w", "e":
            guard let dir = directionMap[command] else {
                return "Unknown direction."
            }
            return move(dir)
            
        case "get":
            guard canActInCurrentRoom() else { return GameError.tooDark.message }
            guard parts.count > 1 else { return "Get what?" }
            return getItem(named: parts[1])
            
        case "drop":
            guard canActInCurrentRoom() else { return GameError.tooDark.message }
            guard parts.count > 1 else { return "Drop what?" }
            
            if parts[1].lowercased() == "gold" {
                return "You cannot drop gold. It's your currency."
            }
            
            return dropItem(named: parts[1])
            
        case "eat":
            guard canActInCurrentRoom() else { return GameError.tooDark.message }
            guard parts.count > 1 else { return "Eat what?" }
            return eatItem(named: parts[1])
            
        case "open":
            guard parts.count > 1 else { return "Open what?" }
            
            let object = parts[1].lowercased()
            if object == "chest" {
                return openChest()
            } else {
                return "You can't open that."
            }
            
        case "help":
            return "Available commands: N, S, W, E, get [item], drop [item], eat [food], open, quit, help"
            
        case "quit":
            gameState.setGameOver()
            return "Game ended."
            
        default:
            return "Unknown command. Available: N, S, W, E, get [item], drop [item], eat[food], open, quit."
        }
    }
}
