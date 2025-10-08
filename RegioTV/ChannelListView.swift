//
//  ChannelListView.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import SwiftUI
    
struct CustomFocusColorButtonStyle: ButtonStyle {
    @Environment(\.isFocused) private var isFocused

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .background(isFocused ? Color.white.opacity(0.1) : Color.clear)
            .foregroundColor(.white)
            .cornerRadius(28)
            .scaleEffect(isFocused ? 1.1 : 1.0)
            .animation(.easeOut(duration: 0.2), value: isFocused)
    }
}

struct ChannelListView: View {
    let selectedChannelFromTopShelf: String?
    @State private var selectedChannel: Channel?
    @State private var pinnedChannelIds: Set<UUID> = []
    
    private let allChannels: [Channel] = {
        let channels = SharedChannelProvider.shared.channels.map { channelData in
            Channel(name: channelData.name, logoURL: channelData.logoURL, streamURL: channelData.streamURL)
        }
        return channels
    }()
    
    private var channels: [Channel] {
        let pinned = allChannels.filter { pinnedChannelIds.contains($0.id) }
        let unpinned = allChannels.filter { !pinnedChannelIds.contains($0.id) }
        return pinned + unpinned
    }
    
    let columns = [
        GridItem(.adaptive(minimum: 300), spacing: 60)
    ]
    
    var body: some View {
        ZStack {
            // Beautiful gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.2, blue: 0.4)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            NavigationView {
                ScrollView {
                    VStack(spacing: 40) {
                        // App Title
                        Text("RegioTV")
                            .font(.system(size: 60, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, Color(red: 0.8, green: 0.9, blue: 1.0)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                            .padding(.top, 40)
                        
                        // Subtitle
                        Text("Selecteer een regionale zender om live te kijken. Duw lang om een kanaal vast te pinnen.")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.bottom, 20)
                        
                        // Channel Grid
                        LazyVGrid(columns: columns, spacing: 50) {
                            ForEach(channels, id: \.id) { channel in
                                ChannelCardView(
                                    channel: channel,
                                    isPinned: pinnedChannelIds.contains(channel.id),
                                    onSelect: {
                                        print("Setting selected channel to: \(channel.name)")
                                        selectedChannel = channel
                                    },
                                    onPin: {
                                        togglePin(for: channel)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 80)
                        .padding(.bottom, 60)
                    }
                }
                .navigationBarHidden(true)
            }
        }
        .onAppear {
            print("📺 ChannelListView appeared with selectedChannelFromTopShelf: \(selectedChannelFromTopShelf ?? "nil")")
            if let channelName = selectedChannelFromTopShelf,
               let channel = allChannels.first(where: { $0.name == channelName }) {
                print("✅ Found channel \(channelName), setting as selected")
                selectedChannel = channel
            }
        }
        .onChange(of: selectedChannelFromTopShelf) { _, newChannelName in
            print("📺 selectedChannelFromTopShelf changed to: \(newChannelName ?? "nil")")
            if let channelName = newChannelName,
               let channel = allChannels.first(where: { $0.name == channelName }) {
                print("✅ Found channel \(channelName), setting as selected")
                selectedChannel = channel
            }
        }
        .onChange(of: selectedChannel) { _, newChannel in
            if newChannel != nil {
                print("Channel changed, presenting video player")
            }
        }
        .fullScreenCover(item: $selectedChannel) { channel in
            VideoPlayerView(channel: channel) {
                print("Dismissing video player")
                selectedChannel = nil
            }
        }
    }
    
    private func togglePin(for channel: Channel) {
        withAnimation(.easeInOut) {
            if pinnedChannelIds.contains(channel.id) {
                pinnedChannelIds.remove(channel.id)
            } else {
                pinnedChannelIds.insert(channel.id)
            }
        }
    }

}

struct ChannelCardView: View {
    let channel: Channel
    let isPinned: Bool
    let onSelect: () -> Void
    let onPin: () -> Void
    @Environment(\.isFocused) var isFocused
    
    var body: some View {
        Button {
            onSelect()
        } label: {
            VStack(spacing: 20) {
                // Logo prominently displayed
                ZStack {
                    if let uiImage = UIImage(named: channel.logoURL) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding(5)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "tv")
                                .font(.system(size: 40))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text(String(channel.name.prefix(3)).uppercased())
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    
                    // Pin indicator
                    if isPinned {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "pin.fill")
                                    .font(.caption)
                                    .foregroundColor(.yellow)
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(width: 200, height: 120)
                
                // Channel name underneath
                Text(channel.name)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            }
            .frame(width: 280, height: 180)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.15, green: 0.15, blue: 0.25).opacity(0.8),
                                Color(red: 0.08, green: 0.08, blue: 0.15).opacity(0.9)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: .black.opacity(0.4),
                        radius: 12,
                        x: 0,
                        y: 6
                    )
            )
            .scaleEffect(isFocused ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
        .buttonStyle(CustomFocusColorButtonStyle())
        .contextMenu {
            Button(action: onPin) {
                Label(isPinned ? "Verwijder pin" : "Pin", systemImage: isPinned ? "pin.slash" : "pin")
            }
        }
    }
}
#Preview {
    ChannelListView(selectedChannelFromTopShelf: nil)
}
