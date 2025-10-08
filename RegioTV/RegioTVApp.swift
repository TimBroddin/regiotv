//
//  RegioTVApp.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import SwiftUI
import SwiftData

@main
struct RegioTVApp: App {
    @State private var selectedChannelFromURL: String?
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Channel.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView(selectedChannelFromTopShelf: selectedChannelFromURL)
                .onOpenURL { url in
                    handleURL(url)
                }
        }
        .modelContainer(sharedModelContainer)
    }
    
    private func handleURL(_ url: URL) {
        print("📱 Received URL: \(url)")
        
        guard url.scheme == "regiotv" else {
            print("❌ Invalid scheme: \(url.scheme ?? "nil")")
            return
        }
        
        guard url.host == "channel" else {
            print("❌ Invalid host: \(url.host ?? "nil")")
            return
        }
        
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let channelName = components.queryItems?.first(where: { $0.name == "name" })?.value else {
            print("❌ Could not extract channel name from URL")
            return
        }
        
        print("✅ Setting selected channel to: \(channelName)")
        selectedChannelFromURL = channelName
    }
}
