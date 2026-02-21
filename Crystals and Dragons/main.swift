import Foundation

// MARK: - Вход в игру

/// Точка входа в игру "Кристаллы и драконы".
print("Welcome to Crystals and Dragons!")

// MARK: - Генерация мира

// Запрашиваем количество комнат у пользователя
print("Enter number of rooms: ", terminator: "")
guard let input = readLine(),
      let roomsCount = Int(input),
      roomsCount > 0 else {
    print("Invalid number. Exiting.")
    exit(1)
}

// Генерируем игровой мир
let (grid, startRoom, keyRoom, chestRoom, maxSteps) = RoomsGenerator.generate(roomsCount: roomsCount)

// MARK: - Инициализация игры

// Создаём ViewModel с сгенерированным миром
let viewModel = GameViewModel(
    grid: grid,
    startRoom: startRoom,
    keyRoom: keyRoom,
    chestRoom: chestRoom,
    maxSteps: maxSteps
)

// Показываем начальную комнату
print(viewModel.describeCurrentRoom())

// MARK: - Игровой цикл

// Основной игровой цикл: выполняем команды, пока игра не закончится
while !viewModel.isGameOver && !viewModel.isVictory {
    let input = ConsoleView.readCommand()
    let response = viewModel.processCommand(input)
    ConsoleView.printMessage(response)
}
