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
    
    func setupPlayer(for channel: Channel) {
        print("🎥 Setting up player for: \(channel.streamURL)")
        guard let url = URL(string: channel.streamURL.trimmingCharacters(in: .whitespacesAndNewlines)) else { 
            print("❌ Invalid URL: \(channel.streamURL)")
            return 
        }
        
        // Get headers based on the streaming provider
        let headers = getHeadersForChannel(channel)
        
        // Create URL asset with headers
        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": headers
        ])
        
        let playerItem = AVPlayerItem(asset: asset)
        
        // Add error handling
        playerItem.addObserver(self, forKeyPath: "status", options: [.old, .new], context: nil)
        
        player = AVPlayer(playerItem: playerItem)
        player?.play()
        
        print("✅ Player setup complete with headers: \(headers.keys.joined(separator: ", "))")
    }
    
    private func getHeadersForChannel(_ channel: Channel) -> [String: String] {
        let streamURL = channel.streamURL.lowercased()
        
        if streamURL.contains("rambla.be") {
            // Headers for Rambla (Clevercast) streams
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate, br",
                "Origin": "https://player.clevercast.com",
                "Referer": "https://player.clevercast.com/",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Sec-Fetch-Site": "cross-site",
                "Sec-Fetch-Mode": "cors",
                "Sec-Fetch-Dest": "empty"
            ]
        } else if streamURL.contains("zendzend.com") {
            // Headers for Zendzend streams
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate, br",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Connection": "keep-alive"
            ]
        } else if streamURL.contains("zndznd.com") {
            // Headers for zndznd streams
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate, br",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Connection": "keep-alive"
            ]
        } else {
            // Generic headers for other streams
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Connection": "keep-alive"
            ]
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        DispatchQueue.main.async {
            if keyPath == "status" {
                if let playerItem = object as? AVPlayerItem {
                    switch playerItem.status {
                    case .readyToPlay:
                        print("✅ Player ready to play")
                    case .failed:
                        let errorMsg: String
                        if let error = playerItem.error {
                            print("❌ Player failed with error: \(error.localizedDescription)")
                            errorMsg = error.localizedDescription
                        } else {
                            errorMsg = "Unknown streaming error"
                        }
                        self.errorMessage = "Failed to load stream: \(errorMsg)"
                        self.showError = true
                    case .unknown:
                        print("⏳ Player status unknown")
                    @unknown default:
                        break
                    }
                }
            }
        }
    }
}

struct VideoPlayerView: View {
    let channel: Channel
    let onDismiss: () -> Void
    @StateObject private var viewModel = VideoPlayerViewModel()
    @State private var showControls = true
    @State private var controlsTimer: Timer?
    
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
                       
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 8) {
                            if let uiImage = UIImage(named: channel.logoURL) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: 200, maxHeight: 80)
                                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                            } else {
                                Text(channel.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.white, Color(red: 0.9, green: 0.95, blue: 1.0)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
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
