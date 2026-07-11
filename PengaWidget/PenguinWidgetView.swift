import SwiftUI
import WidgetKit

/// A view that displays a specific penguin from the sprite sheet based on mood (for widgets)
/// Falls back to emoji for very small sizes since sprite cropping can be unreliable in widgets
struct PenguinWidgetView: View {
    let mood: PetMood
    let size: CGFloat
    
    var body: some View {
        // Use emoji for Dynamic Island since sprite sheets are unreliable in widget extensions
        Text(mood.emoji)
            .font(.system(size: size * 0.8))
            .frame(width: size, height: size)
    }
}
