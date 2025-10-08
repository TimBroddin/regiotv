//
//  ContentView.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    let selectedChannelFromTopShelf: String?
    
    var body: some View {
        ChannelListView(selectedChannelFromTopShelf: selectedChannelFromTopShelf)
    }
}

#Preview {
    ContentView(selectedChannelFromTopShelf: nil)
        .modelContainer(for: Channel.self, inMemory: true)
}
