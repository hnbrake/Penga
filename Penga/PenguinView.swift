import SwiftUI

/// A view that displays a specific penguin from the sprite sheet based on mood
struct PenguinView: View {
    let mood: PetMood
    let size: CGFloat
    
    // The sprite sheet is 4 columns x 2 rows
    // Each penguin is roughly equal sized in the grid
    private let columns: CGFloat = 4
    private let rows: CGFloat = 2
    
    var body: some View {
        GeometryReader { geo in
            Image("Penguin")
                .resizable()
                .interpolation(.none) // Keep pixel art crisp
                .scaledToFill()
                .frame(width: size * columns, height: size * rows)
                .offset(x: -offsetX, y: -offsetY)
        }
        .frame(width: size, height: size)
        .clipped()
    }
    
    /// Maps mood to sprite position (column, row)
    private var spritePosition: (column: Int, row: Int) {
        switch mood {
        case .content:
            return (0, 0)  // Standing neutral
        case .happy:
            return (1, 0)  // Waving
        case .ecstatic:
            return (2, 0)  // Singing with music note
        case .tired:
            return (3, 0)  // Sleeping
        case .sad:
            return (0, 1)  // Crying
        case .hungry:
            return (1, 1)  // Eating fish
        }
    }
    
    private var offsetX: CGFloat {
        CGFloat(spritePosition.column) * size
    }
    
    private var offsetY: CGFloat {
        CGFloat(spritePosition.row) * size
    }
}

/// Compact penguin view for Dynamic Island (uses emoji fallback for small sizes)
struct CompactPenguinView: View {
    let mood: PetMood
    let size: CGFloat
    
    var body: some View {
        if size < 30 {
            // Use emoji for very small sizes (Dynamic Island minimal)
            Text(mood.emoji)
                .font(.system(size: size * 0.8))
        } else {
            PenguinView(mood: mood, size: size)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 20) {
            PenguinView(mood: .content, size: 80)
            PenguinView(mood: .happy, size: 80)
            PenguinView(mood: .ecstatic, size: 80)
        }
        HStack(spacing: 20) {
            PenguinView(mood: .tired, size: 80)
            PenguinView(mood: .sad, size: 80)
            PenguinView(mood: .hungry, size: 80)
        }
    }
    .padding()
    .background(Color.gray.opacity(0.3))
}
