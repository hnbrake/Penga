import SwiftUI
import ActivityKit
import MediaPlayer
import AVFoundation

class PetManager: ObservableObject {
    @Published var petName: String = "Penga"
    @Published var health: Double = 80
    @Published var happiness: Double = 70
    @Published var hunger: Double = 60
    @Published var isLiveActivityActive: Bool = false
    @Published var isListeningToMusic: Bool = false
    
    private var activity: Activity<PetActivityAttributes>?
    private var timer: Timer?
    
    var currentMood: PetMood {
        let average = (health + happiness + hunger) / 3
        
        if hunger < 30 { return .hungry }
        if happiness < 30 { return .sad }
        if health < 30 { return .tired }
        if average > 80 { return .ecstatic }
        if average > 60 { return .happy }
        return .content
    }
    
    init() {
        startStatsDecay()
        setupMusicDetection()
    }
    
    // MARK: - Music Detection
    
    private func setupMusicDetection() {
        // Check initial state
        checkMusicPlayback()
        
        // Observe playback state changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlaybackStateChange),
            name: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: nil
        )
        
        // Start receiving notifications
        MPMusicPlayerController.systemMusicPlayer.beginGeneratingPlaybackNotifications()
        
        // Also check periodically for third-party apps like Spotify/YouTube
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkMusicPlayback()
        }
    }
    
    @objc private func handlePlaybackStateChange() {
        checkMusicPlayback()
    }
    
    private func checkMusicPlayback() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Check if any audio is currently playing
            let nowPlayingInfo = MPNowPlayingInfoCenter.default().nowPlayingInfo
            let isPlaying = nowPlayingInfo != nil && MPMusicPlayerController.systemMusicPlayer.playbackState == .playing
            
            // Also check using AVAudioSession for third-party apps
            let audioSession = AVAudioSession.sharedInstance()
            let isOtherAudioPlaying = audioSession.isOtherAudioPlaying
            
            let wasListening = self.isListeningToMusic
            self.isListeningToMusic = isPlaying || isOtherAudioPlaying
            
            // Update Live Activity if state changed
            if wasListening != self.isListeningToMusic {
                self.updateLiveActivity()
            }
        }
    }
    
    private func startStatsDecay() {
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.decayStats()
        }
    }
    
    private func decayStats() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.hunger = max(0, self.hunger - 2)
            self.happiness = max(0, self.happiness - 1)
            self.health = max(0, self.health - 0.5)
            self.updateLiveActivity()
        }
    }
    
    func feed() {
        withAnimation(.spring()) {
            hunger = min(100, hunger + 25)
            happiness = min(100, happiness + 5)
        }
        updateLiveActivity()
    }
    
    func play() {
        withAnimation(.spring()) {
            happiness = min(100, happiness + 20)
            health = min(100, health + 5)
            hunger = max(0, hunger - 10)
        }
        updateLiveActivity()
    }
    
    func sleep() {
        withAnimation(.spring()) {
            health = min(100, health + 25)
            happiness = min(100, happiness + 10)
        }
        updateLiveActivity()
    }
    
    // MARK: - Live Activity Management
    
    func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities not enabled")
            return
        }
        
        // End any existing activities first
        for activity in Activity<PetActivityAttributes>.activities {
            Task {
                await activity.end(dismissalPolicy: .immediate)
            }
        }
        
        let attributes = PetActivityAttributes(petName: petName)
        let state = PetActivityAttributes.ContentState(
            mood: currentMood,
            health: health,
            happiness: happiness,
            hunger: hunger,
            isListeningToMusic: isListeningToMusic
        )
        
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil),
                pushType: nil
            )
            isLiveActivityActive = true
            print("Started Live Activity: \(activity?.id ?? "unknown")")
        } catch {
            print("Error starting Live Activity: \(error)")
        }
    }
    
    func updateLiveActivity() {
        guard isLiveActivityActive else { return }
        
        // Get the current state values
        let newState = PetActivityAttributes.ContentState(
            mood: currentMood,
            health: health,
            happiness: happiness,
            hunger: hunger,
            isListeningToMusic: isListeningToMusic
        )
        
        // Update all running activities for this app
        Task {
            for activity in Activity<PetActivityAttributes>.activities {
                await activity.update(
                    ActivityContent(state: newState, staleDate: nil)
                )
            }
        }
    }
    
    func stopLiveActivity() {
        Task {
            for activity in Activity<PetActivityAttributes>.activities {
                await activity.end(dismissalPolicy: .immediate)
            }
            await MainActor.run {
                isLiveActivityActive = false
                activity = nil
            }
        }
    }
}
