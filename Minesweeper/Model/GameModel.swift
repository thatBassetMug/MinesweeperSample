import SwiftUI

@Observable
final class GameModel {
    private(set) var cells: [[Cell]] = []
    private(set) var state: GameState = .notStarted
    var difficulty: GameDifficulty = .beginner
    
    init() {
        changeDifficulty(to: difficulty)
    }
    
    func changeDifficulty(to difficulty: GameDifficulty) {
        self.cells = []
        self.difficulty = difficulty
        for _ in 0..<difficulty.gridHeight {
            var row: [Cell] = []
            for _ in 0..<difficulty.gridWidth {
                row.append(Cell())
            }
            cells.append(row)
        }
        self.state = .notStarted
    }
    
    func checkGameState() { // hidden cells are only mines, all other cells revealed
        guard self.state == .inProgress else { return }
        let cellsMap = cells.flatMap { $0 }
        if cellsMap.allSatisfy({
            if $0.isHidden {
                return $0.revealedContent == .mine
            }
            
            return !$0.isHidden
        })  {
            self.state = .win
        } else if cellsMap.filter({ !$0.isHidden }).contains(where: { $0.revealedContent == .mine }) {
            self.state = .lose
        }
    }
    
    func description(coord: Coord) -> String {
        guard let cell = cell(coord) else { return "e"}
        return cell.isHidden ? cell.hiddenContent.description : cell.revealedContent.description
//        return cell.revealedContent.description
    }
    
    func fillFor(coord: Coord) -> Bool {
        cell(coord)?.isHidden ?? false
    }
    
    private func cell(_ coord: Coord) -> Cell? {
        guard coord.row >= 0,
              coord.row < difficulty.gridHeight,
              coord.col >= 0,
              coord.col < difficulty.gridWidth
        else {
            return nil
        }
        
        return cells[coord.row][coord.col]
    }
    
    func tap(coord: Coord){
        guard let cell = cell(coord), cell.isHidden else { return }
        // cycle hidden state
        switch cell.hiddenContent {
        case .empty:
            cell.setHiddenContent(to: .question)
        case .question:
            cell.setHiddenContent(to: .flag)
        case .flag:
            cell.setHiddenContent(to: .empty)
        }
    }
    
    func press(coord: Coord) {
        if self.state == .notStarted {
            generateMines(avoiding: coord)
        }
        
        guard let cell = cell(coord), cell.isHidden, cell.hiddenContent != .flag else { return }
        
        var stack = [coord]
        var seen = [coord]
        cell.reveal() // always reveal tapped mine
        reveal(stack: &stack, seen: &seen)

        checkGameState()
    }
    
    
    // 1 2 3
    // 4 x 5
    // 6 7 8
    private func neighborsOf(_ coord: Coord, seen: [Coord]) -> [(Coord, Cell)] {
        var neighbors: [(Coord, Cell)] = []

        for r in (coord.row - 1)...(coord.row + 1) {
            for c in (coord.col - 1)...(coord.col + 1) {
                let ncoord = Coord(row: r, col: c)
                guard let cell = cell(ncoord), !seen.contains(ncoord) else { continue }
                neighbors.append((ncoord, cell))
            }
        }
        
        return neighbors
    }
    
    // clue count is already set when the game is created;
    // just reveal and add neighbors if empty or clue,
    // don't reveal and don't add neighbors otherwise
    private func reveal(stack: inout [Coord], seen: inout [Coord]) {
        guard !stack.isEmpty else {
            return
        }
        
        let coord = stack.removeFirst()
        guard let cell = cell(coord) else { return }
        
        switch cell.revealedContent {
        case .empty:
            let neighbors = neighborsOf(coord, seen: seen)
            stack.append(contentsOf: neighbors.map { $0.0 })
            seen.append(contentsOf: neighbors.map { $0.0 })
            cell.reveal()
        case .clue:
//            let neighbors = neighborsOf(coord, seen: seen).filter { $0.1.revealedContent != .mine }
//            stack.append(contentsOf: neighbors.map { $0.0 })
//            seen.append(contentsOf: neighbors.map { $0.0 })
            cell.reveal()
        case .mine:
            break
            
        }
        
        reveal(stack: &stack, seen: &seen)
    }
    
    private func countMinesFor(_ coord: Coord) -> Int {
        var count = 0
        for r in (coord.row - 1)...(coord.row + 1) {
            for c in (coord.col - 1)...(coord.col + 1) {
                let ncoord = Coord(row: r, col: c)
                guard ncoord != coord, let cell = cell(ncoord) else { continue }
                
                count = cell.revealedContent == .mine ? count + 1 : count
            }
        }
        
        return count
    }
    
    private func generateMines(avoiding coord: Coord) {
        let emptyCoords = [coord] + neighborsOf(coord, seen: []).map { $0.0 }
        
        var availableCoords: [Coord] = []
        
        for r in 0..<difficulty.gridHeight {
            for c in 0..<difficulty.gridWidth {
                let coord = Coord(row: r, col: c)
                
                guard !emptyCoords.contains(coord) else { continue }
                
                availableCoords.append(coord)
            }
        }
        
        availableCoords.shuffle()
        
        (0..<difficulty.mineCount).forEach { _ in
            let coord = availableCoords.removeLast()
            cell(coord)?.setRevealedContent(to: .mine)
        }
        
        self.state = .inProgress
        
        (availableCoords + emptyCoords).forEach { remainingCoord in
            let clueCount = countMinesFor(remainingCoord)
            guard clueCount > 0 else {
                return
            }
            cell(remainingCoord)?.setRevealedContent(to: .clue(clueCount))
        }
    }
}


