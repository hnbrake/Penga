import SwiftUI

@main
struct PengaApp: App {
    @StateObject private var petManager = PetManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(petManager)
        }
    }
}
