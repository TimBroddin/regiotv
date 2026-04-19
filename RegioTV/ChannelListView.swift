//
//  ChannelListView.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import SwiftUI
import AVKit

struct ChannelListView: View {
    let selectedChannelFromTopShelf: String?

    @State private var selectedChannel: Channel?
    @State private var pinnedChannelIds: Set<UUID> = []
    @FocusState private var focusedChannelID: UUID?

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

    private var pinnedChannels: [Channel] {
        channels.filter { pinnedChannelIds.contains($0.id) }
    }

    private var availableChannels: [Channel] {
        channels.filter { !pinnedChannelIds.contains($0.id) }
    }

    private var featuredChannel: Channel {
        if let focusedChannel {
            return focusedChannel
        }

        return channels.first ?? allChannels[0]
    }

    private var focusedChannel: Channel? {
        guard let focusedChannelID else {
            return nil
        }

        return channels.first(where: { $0.id == focusedChannelID })
    }

    private var featuredChannelData: ChannelData? {
        SharedChannelProvider.shared.channelByName(featuredChannel.name)
    }
    
    var body: some View {
        ZStack {
            backgroundView

            VStack(spacing: 0) {
                heroSection

                ScrollView(.vertical) {
                    VStack(alignment: .leading, spacing: 54) {
                        if !pinnedChannels.isEmpty {
                            ChannelRailView(
                                title: "Vastgezet",
                                subtitle: "Je snelle selectie voor dagelijkse lokale updates.",
                                channels: pinnedChannels,
                                pinnedChannelIds: pinnedChannelIds,
                                focusedChannelID: $focusedChannelID,
                                onSelect: selectChannel,
                                onPin: togglePin
                            )
                        }

                        ChannelRailView(
                            title: pinnedChannels.isEmpty ? "Alle regionale zenders" : "Meer uit de regio",
                            subtitle: "",
                            channels: availableChannels,
                            pinnedChannelIds: pinnedChannelIds,
                            focusedChannelID: $focusedChannelID,
                            onSelect: selectChannel,
                            onPin: togglePin
                        )
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 90)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            if let channelName = selectedChannelFromTopShelf,
               let channel = allChannels.first(where: { $0.name == channelName }) {
                selectedChannel = channel
                focusedChannelID = channel.id
                return
            }

            if focusedChannelID == nil {
                focusedChannelID = channels.first?.id
            }
        }
        .onChange(of: selectedChannelFromTopShelf) { _, newChannelName in
            guard let channelName = newChannelName,
                  let channel = allChannels.first(where: { $0.name == channelName }) else {
                return
            }

            focusedChannelID = channel.id
            selectedChannel = channel
        }
        .fullScreenCover(item: $selectedChannel) { channel in
            VideoPlayerView(channel: channel) {
                selectedChannel = nil
            }
        }
    }

    private var backgroundView: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.07, blue: 0.10), Color(red: 0.02, green: 0.03, blue: 0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if let featuredChannelData {
                RadialGradient(
                    colors: [
                        Color(uiColor: featuredChannelData.gradientColors[0]).opacity(0.55),
                        Color(uiColor: featuredChannelData.gradientColors[1]).opacity(0.15),
                        Color.clear
                    ],
                    center: .topTrailing,
                    startRadius: 120,
                    endRadius: 720
                )
                .ignoresSafeArea()
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: featuredChannel.id)
    }

    private var heroSection: some View {
        HStack(alignment: .bottom, spacing: 54) {
            VStack(alignment: .leading, spacing: 18) {
                Text("RegioTV")
                    .font(.system(size: 78, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                HStack(spacing: 12) {
                    Label(featuredChannelData?.region ?? "Live", systemImage: "dot.radiowaves.left.and.right")
                    Text("Hou ingedrukt om vast te zetten")
                }
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.88))

                HStack(spacing: 16) {
                    Text(featuredChannel.name)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("LIVE")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.14), in: Capsule())
                }
            }

            Spacer(minLength: 0)

            FeaturedChannelPanel(channel: featuredChannel, channelData: featuredChannelData)
        }
        .padding(.horizontal, 72)
        .padding(.top, 78)
        .padding(.bottom, 56)
    }

    private func selectChannel(_ channel: Channel) {
        selectedChannel = channel
    }

    private func togglePin(_ channel: Channel) {
        withAnimation(.easeInOut(duration: 0.25)) {
            if pinnedChannelIds.contains(channel.id) {
                pinnedChannelIds.remove(channel.id)
            } else {
                pinnedChannelIds.insert(channel.id)
            }
        }
    }
}

struct ChannelRailView: View {
    let title: String
    let subtitle: String
    let channels: [Channel]
    let pinnedChannelIds: Set<UUID>
    @FocusState.Binding var focusedChannelID: UUID?
    let onSelect: (Channel) -> Void
    let onPin: (Channel) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.system(size: 22, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.68))
            }
            .padding(.horizontal, 72)

            ScrollView(.horizontal) {
                HStack(spacing: 28) {
                    ForEach(channels, id: \.id) { channel in
                        ChannelCardView(
                            channel: channel,
                            isPinned: pinnedChannelIds.contains(channel.id),
                            isFocused: focusedChannelID == channel.id,
                            onSelect: { onSelect(channel) },
                            onPin: { onPin(channel) }
                        )
                        .focused($focusedChannelID, equals: channel.id)
                    }
                }
                .padding(.horizontal, 72)
                .padding(.vertical, 14)
            }
            .scrollIndicators(.hidden)
        }
    }
}

struct FeaturedChannelPanel: View {
    let channel: Channel
    let channelData: ChannelData?
    @StateObject private var previewModel = StreamPreviewViewModel()

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .fill(panelGradient)

            Group {
                if let player = previewModel.player, previewModel.isReady {
                    StreamPreviewSurfaceView(player: player)
                } else {
                    panelGradient
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))

            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
        .frame(width: 520, height: 292)
        .shadow(color: .black.opacity(0.30), radius: 30, x: 0, y: 18)
        .onAppear {
            previewModel.setupPlayer(for: channel)
        }
        .onChange(of: channel.id) { _, _ in
            previewModel.setupPlayer(for: channel)
        }
        .onDisappear {
            previewModel.stop()
        }
    }

    private var panelGradient: LinearGradient {
        let colors = channelData?.gradientColors ?? [UIColor.darkGray, UIColor.black]

        return LinearGradient(
            colors: [
                Color(uiColor: colors[0]).opacity(0.95),
                Color(uiColor: colors[1]).opacity(0.90)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct ChannelCardView: View {
    let channel: Channel
    let isPinned: Bool
    let isFocused: Bool
    let onSelect: () -> Void
    let onPin: () -> Void

    private var channelData: ChannelData? {
        SharedChannelProvider.shared.channelByName(channel.name)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(logoGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .stroke(.white.opacity(isFocused ? 0.24 : 0.08), lineWidth: 1)
                    )

                if let uiImage = UIImage(named: channel.logoURL) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 18)
                        .scaleEffect(isFocused ? 1.02 : 1.0)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "tv")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(String(channel.name.prefix(3)).uppercased())
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                
                if isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white.opacity(0.95))
                        .padding(14)
                }
            }
            .frame(width: 300, height: 176)

            VStack(alignment: .leading, spacing: 8) {
                Text(channel.name)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(channelData?.region ?? "Regionale zender")
                    .font(.system(size: 19, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                    .lineLimit(1)
            }
        }
        .frame(width: 300, alignment: .leading)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(isFocused ? Color.white.opacity(0.07) : Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(.white.opacity(isFocused ? 0.34 : 0.10), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(isFocused ? 0.34 : 0.18), radius: isFocused ? 24 : 16, x: 0, y: isFocused ? 12 : 8)
        .scaleEffect(isFocused ? 1.03 : 1.0)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .focusable(true)
        .focusEffectDisabled()
        .onTapGesture {
            onSelect()
        }
        .contextMenu {
            Button(action: onPin) {
                Label(isPinned ? "Verwijder pin" : "Pin", systemImage: isPinned ? "pin.slash" : "pin")
            }
        }
    }

    private var logoGradient: LinearGradient {
        let colors = channelData?.gradientColors ?? [UIColor.darkGray, UIColor.black]

        return LinearGradient(
            colors: [
                Color(uiColor: colors[0]).opacity(isFocused ? 1.0 : 0.88),
                Color(uiColor: colors[1]).opacity(0.92)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

#Preview {
    ChannelListView(selectedChannelFromTopShelf: nil)
}
