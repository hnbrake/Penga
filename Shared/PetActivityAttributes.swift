import ActivityKit
import SwiftUI

struct PetActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var mood: PetMood
        var health: Double
        var happiness: Double
        var hunger: Double
        var isListeningToMusic: Bool = false
    }
    
    var petName: String
}

enum PetMood: String, Codable {
    case ecstatic
    case happy
    case content
    case hungry
    case tired
    case sad
    
    var emoji: String {
        switch self {
        case .ecstatic: return "🐧"
        case .happy: return "🐧"
        case .content: return "🐧"
        case .hungry: return "🐟"
        case .tired: return "💤"
        case .sad: return "🥺"
        }
    }
    
    var description: String {
        switch self {
        case .ecstatic: return "Ecstatic!"
        case .happy: return "Happy"
        case .content: return "Content"
        case .hungry: return "Hungry..."
        case .tired: return "Sleepy..."
        case .sad: return "Needs love"
        }
    }
    
    var spriteName: String {
        switch self {
        case .ecstatic: return "penguin-wave"
        case .happy: return "penguin-happy"
        case .content: return "penguin-idle"
        case .hungry: return "penguin-eat"
        case .tired: return "penguin-sleep"
        case .sad: return "penguin-sad"
        }
    }
}
