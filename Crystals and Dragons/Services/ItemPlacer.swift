import Foundation

/// Размещает предметы и свойства по комнатам лабиринта.
/// Отвечает за расстановку: тёмных комнат, золота, еды, ключа, сундука и факела.
class ItemPlacer {
    
    //MARK: - Свойства
    
    /// Вероятность того, что комната будет тёмной.
    private let darkRoomProbability: Double
    
    /// Вероятность наличия золота в комнате.
    private let goldProbability: Double
    
    /// Вероятность наличия еды в комнате.
    private let foodProbability: Double
    
    //MARK: - Инициализатор
    
    /// Создаёт экземпляр ItemPlacer с заданными вероятностями.
    /// - Parameters:
    ///   - darkRoomProbability: Вероятность тёмной комнаты.
    ///   - goldProbability: Вероятность золота в комнате.
    ///   - foodProbability: Вероятность еды в комнате.
    init(darkRoomProbability: Double = 0.2,
         goldProbability: Double = 0.3,
         foodProbability: Double = 0.2) {
        self.darkRoomProbability = darkRoomProbability
        self.goldProbability = goldProbability
        self.foodProbability = foodProbability
    }
    
    //MARK: - Публичные методы
    
    /// Размещает все предметы и свойства по комнатам.
    /// - Parameters:
    ///   - rooms: Массив всех комнат в лабиринте.
    ///   - startRoom: Стартовая комната (ключ и сундук не могут быть в ней).
    /// - Returns: Кортеж с комнатами, где находятся ключ и сундук.
    func placeItems(in rooms: [Room], startRoom: Room) -> (keyRoom: Room, chestRoom: Room) {
        // 1. Помечаем тёмные комнаты
        markDarkRooms(in: rooms)
        
        // 2. Размещаем золото
        placeGold(in: rooms)
        
        // 3. Размещаем еду
        placeFood(in: rooms)
        
        // 4. Размещаем ключ, сундук и факел
        return placeSpecialItems(in: rooms, startRoom: startRoom)
        }
        
    //MARK: - Приватные методы
    
    /// Помечает комнаты как тёмные с заданной вероятностью.
    private func markDarkRooms(in rooms: [Room]) {
        for room in rooms where Double.random(in: 0...1) < darkRoomProbability {
            room.isDark = true
        }
    }
        
    /// Размещает золото в комнатах с заданной вероятностью.
    private func placeGold(in rooms: [Room]) {
        for room in rooms where Double.random(in: 0...1) < goldProbability {
            let amount = Int.random(in: 10...100)
            room.items.append(Gold(amount: amount))
        }
    }
        
    /// Размещает еду в комнатах с заданной вероятностью.
    private func placeFood(in rooms: [Room]) {
        for room in rooms where Double.random(in: 0...1) < foodProbability {
            room.items.append(Food.randomFood())
        }
    }
    
    /// Размещает ключ, сундук и факел в случайных комнатах.
    /// - Parameters:
    ///   - rooms: Массив всех комнат.
    ///   - startRoom: Стартовая комната (исключается для ключа и сундука).
    /// - Returns: Кортеж с комнатами ключа и сундука.
    private func placeSpecialItems(in rooms: [Room], startRoom: Room) -> (keyRoom: Room, chestRoom: Room) {
        
        let nonStartRooms = rooms.filter { $0 !== startRoom }
        
        // Выбираем комнаты для ключа и сундука
        let (keyRoom, chestRoom) = selectKeyAndChestRooms(from: nonStartRooms, startRoom: startRoom)
        
        // Выбираем случайную комнату для факела
        let torchRoom = rooms.randomElement()!
        
        // Размещаем предметы
        keyRoom.items.append(Key())
        chestRoom.items.append(Chest())
        torchRoom.items.append(Torchlight())
        
        return (keyRoom, chestRoom)
    }
    
    /// Выбирает комнаты для ключа и сундука.
    /// - Parameters:
    ///   - nonStartRooms: Комнаты, исключая стартовую.
    ///   - startRoom: Стартовая комната (на случай, если нет других).
    /// - Returns: Кортеж с комнатами ключа и сундука.
    private func selectKeyAndChestRooms(from nonStartRooms: [Room], startRoom: Room) -> (keyRoom: Room, chestRoom: Room) {
        
        if nonStartRooms.isEmpty {
            // Только стартовая комната
            return (startRoom, startRoom)
        }
        
        if nonStartRooms.count == 1 {
            // Только одна нестартовая комната
            let room = nonStartRooms[0]
            return (room, room)
        }
        
        // Две и более нестартовых комнат - выбираем разные

        guard let keyRoom = nonStartRooms.randomElement() else {
            fatalError("Logic error: nonStartRooms should have at least 2 elements")
        }
        
        var chestRoom: Room
        
        repeat {
            guard let candidate = nonStartRooms.randomElement() else {
                fatalError("Logic error: nonStartRooms should not be empty")
            }
            chestRoom = candidate
        } while chestRoom === keyRoom
        
        return (keyRoom, chestRoom)
    }
}
