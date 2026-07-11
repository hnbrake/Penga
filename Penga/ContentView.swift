import SwiftUI
import ActivityKit

struct ContentView: View {
    @EnvironmentObject var petManager: PetManager
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Pet Display
                VStack(spacing: 24) {
                    // Cute Penguin Pet - shows listening sprite when music is playing
                    ZStack {
                        if petManager.isListeningToMusic {
                            Image("penguin-listening")
                                .resizable()
                                .interpolation(.high)
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 160, height: 160)
                        } else {
                            PenguinView(mood: petManager.currentMood, size: 160)
                        }
                    }
                    .scaleEffect(isAnimating ? 1.03 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
                    
                    // Pet Name
                    HStack(spacing: 8) {
                        Text(petManager.petName)
                            .font(.system(size: 28, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        
                        if petManager.isListeningToMusic {
                            Text("🎵")
                                .font(.system(size: 20))
                        }
                    }
                    
                    // Mood Label
                    Text(petManager.isListeningToMusic ? "Vibing to music" : petManager.currentMood.description)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                // Stats
                HStack(spacing: 32) {
                    StatView(icon: "heart.fill", value: petManager.health, color: .red)
                    StatView(icon: "face.smiling.fill", value: petManager.happiness, color: .yellow)
                    StatView(icon: "fork.knife", value: petManager.hunger, color: .orange)
                }
                .padding(.vertical, 20)
                
                // Action Buttons
                HStack(spacing: 16) {
                    ActionButton(icon: "fork.knife", label: "Feed") {
                        petManager.feed()
                    }
                    
                    ActionButton(icon: "gamecontroller.fill", label: "Play") {
                        petManager.play()
                    }
                    
                    ActionButton(icon: "moon.fill", label: "Sleep") {
                        petManager.sleep()
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Dynamic Island Toggle
                Button(action: {
                    if petManager.isLiveActivityActive {
                        petManager.stopLiveActivity()
                    } else {
                        petManager.startLiveActivity()
                    }
                }) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(petManager.isLiveActivityActive ? Color.green : Color.gray.opacity(0.5))
                            .frame(width: 8, height: 8)
                        
                        Text(petManager.isLiveActivityActive ? "Live on Dynamic Island" : "Show on Dynamic Island")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                    )
                }
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            isAnimating = true
        }
    }
}

struct StatView: View {
    let icon: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            // Circular progress
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 56, height: 56)
                
                Circle()
                    .trim(from: 0, to: value / 100)
                    .stroke(color.opacity(0.8), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color.opacity(0.8))
            }
            
            Text("\(Int(value))%")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(.gray)
        }
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation {
                    isPressed = false
                }
            }
            action()
        }) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.9))
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(PetManager())
}
