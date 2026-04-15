import SwiftUI

struct ContentView: View {
    @State var game = GameModel()
    @State var difficulty: GameDifficulty = .expert
    var body: some View {
        VStack(spacing: 4) {
            difficultyPicker()
            gameBoard()
                .overlay {
                    gameOverOverlay()
                }
            Spacer()
        }.padding()
    }
    
    @ViewBuilder
    private func gameOverOverlay() -> some View {
        if game.state == .win || game.state == .lose {
            ZStack {
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .border(game.state == .win ? Color.green : Color.red)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                VStack {
                    Text(game.state == .win ? "You won!" : "You lost!")
                    Button(action: {
                        game.changeDifficulty(to: game.difficulty)
                    }) {
                        Text("New game")
                    }
                }
                .padding()
                .background(Color.white)
                .border(game.state == .win ? Color.green : Color.red)
            }
        }
    }
    
    @ViewBuilder
    private func difficultyPicker() -> some View {
        HStack {
            Text("Difficulty:")
            Picker("Pick a difficulty", selection: $game.difficulty) {
                ForEach(GameDifficulty.allCases, id:\.self) { difficulty in
                    Text(difficulty.description)
                        .tag(difficulty)
                }
            }
            .pickerStyle(.automatic)
            .disabled(game.state != .notStarted )
        }
    }
    
    @ViewBuilder
    private func gameBoard() -> some View {
        VStack(spacing: 0){
            ForEach(0..<game.difficulty.gridHeight, id: \.self) { rowIndex in
                HStack(spacing: 0) {
                    ForEach(0..<game.difficulty.gridWidth, id: \.self) { colIndex in
                        contentsFor(rowIndex, colIndex)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func contentsFor(_ row: Int, _ col: Int) -> some View {
        let coord = Coord(row: row, col: col)
        Rectangle()
            .fill(Color.gray.opacity(game.fillFor(coord: coord) ? 1 : 0.3))
            .border(Color.init(uiColor: UIColor.darkGray))
            .overlay {
                Text(game.description(coord: coord))
                    .font(.caption)
            }
            .onTapGesture {
                game.tap(coord: coord)
            }
            .onLongPressGesture {
                game.press(coord: coord)
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview {
    ContentView()
}
