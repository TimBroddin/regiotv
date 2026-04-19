//
//  VideoPlayerView.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import SwiftUI
import AVKit

class VideoPlayerViewModel: NSObject, ObservableObject {
    @Published var player: AVPlayer?
    @Published var showError = false
    @Published var errorMessage = ""
    private var statusObserver: NSKeyValueObservation?
    private var loadTask: Task<Void, Never>?
    
    func setupPlayer(for channel: Channel) {
        print("🎥 Setting up player for: \(channel.streamURL)")
        loadTask?.cancel()
        player?.pause()
        player = nil
        showError = false
        errorMessage = ""

        loadTask = Task { [weak self] in
            guard let self else {
                return
            }

            guard let playerItem = await StreamPlaybackFactory.makePlayerItem(for: channel),
                  !Task.isCancelled else {
                await MainActor.run {
                    self.errorMessage = "Failed to load stream."
                    self.showError = true
                }
                return
            }

            await MainActor.run {
                self.statusObserver = playerItem.observe(\.status, options: [.old, .new]) { [weak self] playerItem, _ in
                    DispatchQueue.main.async {
                        switch playerItem.status {
                        case .readyToPlay:
                            print("✅ Player ready to play")
                        case .failed:
                            let errorMsg = playerItem.error?.localizedDescription ?? "Unknown streaming error"
                            print("❌ Player failed with error: \(errorMsg)")
                            self?.errorMessage = "Failed to load stream: \(errorMsg)"
                            self?.showError = true
                        case .unknown:
                            print("⏳ Player status unknown")
                        @unknown default:
                            break
                        }
                    }
                }

                self.player = AVPlayer(playerItem: playerItem)
                self.player?.play()
            }
        }
    }

    deinit {
        loadTask?.cancel()
        statusObserver = nil
    }
}

struct VideoPlayerView: View {
    let channel: Channel
    let onDismiss: () -> Void

    @StateObject private var viewModel = VideoPlayerViewModel()
    @State private var showControls = true
    @State private var controlsTimer: Timer?

    private var channelData: ChannelData? {
        SharedChannelProvider.shared.channelByName(channel.name)
    }
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            if let player = viewModel.player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onTapGesture {
                        toggleControls()
                    }
            } else {
                VStack(spacing: 30) {
                    ProgressView()
                        .scaleEffect(2.0)
                        .tint(.white)
                    
                    Text("Laden van \(channel.name)...")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            
            if showControls {
                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Terug om te bladeren")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.68))

                            HStack(spacing: 14) {
                                Text(channel.name)
                                    .font(.system(size: 38, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)

                                if let region = channelData?.region {
                                    Text(region)
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.82))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(.white.opacity(0.12), in: Capsule())
                                }
                            }

                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                                    .opacity(0.8)
                                
                                Text("LIVE")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.red, Color.red.opacity(0.8)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    )
                                    .shadow(color: .red.opacity(0.4), radius: 4, x: 0, y: 2)
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.vertical, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(.black.opacity(0.38))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                                        .stroke(.white.opacity(0.10), lineWidth: 1)
                                )
                        )

                        Spacer()

                        if let uiImage = UIImage(named: channel.logoURL) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: 220, maxHeight: 88)
                                .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 60)
                    .padding(.top, 60)
                    
                    Spacer()
                }
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.3), value: showControls)
            }
        }
        .onAppear {
            viewModel.setupPlayer(for: channel)
            startControlsTimer()
        }
        .onDisappear {
            viewModel.player?.pause()
            controlsTimer?.invalidate()
        }
        .focusable(true)
        .onExitCommand {
            onDismiss()
        }
        .alert("Streaming Error", isPresented: $viewModel.showError) {
            Button("OK") {
                onDismiss()
            }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    private func toggleControls() {
        withAnimation {
            showControls.toggle()
        }
        
        if showControls {
            startControlsTimer()
        } else {
            controlsTimer?.invalidate()
        }
    }
    
    private func startControlsTimer() {
        controlsTimer?.invalidate()
        controlsTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            withAnimation {
                showControls = false
            }
        }
    }
}

#Preview {
    VideoPlayerView(
        channel: Channel(
            name: "Sample Channel",
            logoURL: "https://via.placeholder.com/200x100",
            streamURL: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"
        )
    ) {
        // Dismiss action
    }
}
