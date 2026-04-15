enum GameDifficulty: String, CaseIterable, Identifiable {
    case beginner
    case intermediate
    case expert
    
    var id: Self { self }
    
    var gridHeight: Int {
        switch self {
        case .beginner: 9
        case .intermediate: 16
        case .expert: 30
        }
    }
    
    var gridWidth: Int {
        switch self {
        case .beginner: 9
        case .intermediate: 16
        case .expert: 16
        }
    }
    
    var mineCount: Int {
        switch self {
        case .beginner: 10
        case .intermediate: 40
        case .expert: 99
        }
    }
    
    var description: String {
        return self.rawValue
    }
}
