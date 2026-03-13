import Foundation

struct PlayerState: Codable {
    var money: Int
    var day: Int
}

struct CafeState: Codable {
    var tables: Int
    var serviceSpeedLevel: Int
    var priceLevel: Int
}

struct GameState: Codable {
    var player: PlayerState
    var cafe: CafeState
}

final class GameStateStorage {
    private let key = "GameState"

    func save(_ state: GameState) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func load() -> GameState? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode(GameState.self, from: data)
    }

    func reset() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

