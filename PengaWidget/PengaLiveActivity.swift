import ActivityKit
import WidgetKit
import SwiftUI

// Helper view to display a penguin sprite
struct PenguinSpriteView: View {
    let size: CGFloat
    let spriteName: String
    
    // Available sprites: penguin-idle, penguin-wave, penguin-happy, penguin-sleep,
    //                    penguin-sad, penguin-eat, penguin-holiday, penguin-walk, penguin-listening
    init(size: CGFloat, sprite: String = "penguin-idle") {
        self.size = size
        self.spriteName = sprite
    }
    
    var body: some View {
        Image(spriteName)
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
    }
}

// Helper to get the correct sprite based on music state
func currentSprite(mood: PetMood, isListeningToMusic: Bool) -> String {
    if isListeningToMusic {
        return "penguin-listening"
    }
    return mood.spriteName
}

struct PengaLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PetActivityAttributes.self) { context in
            // Lock Screen / Banner UI
            LockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI - Minimal single-row layout
                DynamicIslandExpandedRegion(.leading) {
                    let sprite = currentSprite(mood: context.state.mood, isListeningToMusic: context.state.isListeningToMusic)
                    HStack(spacing: 8) {
                        PenguinSpriteView(size: 36, sprite: sprite)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(context.attributes.petName)
                                .font(.caption.bold())
                                .foregroundColor(.white)
                            Text(context.state.isListeningToMusic ? "Vibing 🎵" : context.state.mood.description)
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    let wellness = (context.state.health + context.state.happiness + context.state.hunger) / 3
                    HStack(spacing: 4) {
                        Text("✨")
                            .font(.caption)
                        Text("\(Int(wellness))%")
                            .font(.caption.bold())
                            .foregroundColor(wellnessColor(wellness))
                    }
                }
            } compactLeading: {
                // Compact Leading - Pet penguin
                let sprite = currentSprite(mood: context.state.mood, isListeningToMusic: context.state.isListeningToMusic)
                PenguinSpriteView(size: 24, sprite: sprite)
            } compactTrailing: {
                // Compact Trailing - Overall wellness (average of all stats)
                let wellness = (context.state.health + context.state.happiness + context.state.hunger) / 3
                HStack(spacing: 2) {
                    Text(context.state.isListeningToMusic ? "🎵" : "✨")
                        .font(.caption2)
                    Text("\(Int(wellness))%")
                        .font(.caption2.bold())
                        .foregroundColor(wellnessColor(wellness))
                }
            } minimal: {
                // Minimal - Just the pet penguin
                let sprite = currentSprite(mood: context.state.mood, isListeningToMusic: context.state.isListeningToMusic)
                PenguinSpriteView(size: 20, sprite: sprite)
            }
        }
    }
    
    func wellnessColor(_ value: Double) -> Color {
        if value > 70 { return .green }
        if value > 40 { return .orange }
        return .red
    }
}

struct LockScreenView: View {
    let context: ActivityViewContext<PetActivityAttributes>
    
    var body: some View {
        let sprite = currentSprite(mood: context.state.mood, isListeningToMusic: context.state.isListeningToMusic)
        
        HStack(spacing: 16) {
            // Pet penguin sprite - matches current mood or listening state
            PenguinSpriteView(size: 50, sprite: sprite)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(context.attributes.petName)
                    .font(.headline.bold())
                
                Text(context.state.isListeningToMusic ? "Vibing to music 🎵" : context.state.mood.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    Label("\(Int(context.state.health))%", systemImage: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                    
                    Label("\(Int(context.state.happiness))%", systemImage: "face.smiling.fill")
                        .font(.caption)
                        .foregroundColor(.yellow)
                    
                    Label("\(Int(context.state.hunger))%", systemImage: "fork.knife")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview("Live Activity", as: .content, using: PetActivityAttributes(petName: "Penga")) {
    PengaLiveActivity()
} contentStates: {
    PetActivityAttributes.ContentState(mood: .happy, health: 80, happiness: 70, hunger: 60, isListeningToMusic: false)
    PetActivityAttributes.ContentState(mood: .happy, health: 80, happiness: 70, hunger: 60, isListeningToMusic: true)
    PetActivityAttributes.ContentState(mood: .hungry, health: 50, happiness: 40, hunger: 20, isListeningToMusic: false)
}
