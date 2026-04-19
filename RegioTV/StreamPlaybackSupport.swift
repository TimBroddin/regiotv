//
//  StreamPlaybackSupport.swift
//  RegioTV
//
//  Created by Codex on 19/04/2026.
//

import Foundation
import AVFoundation
import SwiftUI
import UIKit

enum StreamPlaybackFactory {
    static func makePlayerItem(for channel: Channel) async -> AVPlayerItem? {
        guard let url = await resolvedStreamURL(for: channel) else {
            return nil
        }

        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": headers(for: channel, resolvedURL: url)
        ])

        return AVPlayerItem(asset: asset)
    }

    static func resolvedStreamURL(for channel: Channel) async -> URL? {
        if channel.name.lowercased() == "ring" {
            return await resolveRingStreamURL()
        }

        return URL(string: channel.streamURL.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func headers(for channel: Channel, resolvedURL: URL) -> [String: String] {
        let streamURL = resolvedURL.absoluteString.lowercased()

        if streamURL.contains("rambla.be") {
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
        } else if streamURL.contains("zendzend.com") || streamURL.contains("zndznd.com") {
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate, br",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Connection": "keep-alive"
            ]
        } else {
            return [
                "Accept": "*/*",
                "Accept-Language": "en-US,en;q=0.9",
                "Accept-Encoding": "gzip, deflate",
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15",
                "Connection": "keep-alive"
            ]
        }
    }

    private static func resolveRingStreamURL() async -> URL? {
        guard let pageURL = URL(string: "https://www.ringtv.be/kijk-ring") else {
            return nil
        }

        var request = URLRequest(url: pageURL)
        request.timeoutInterval = 10

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) else {
                return nil
            }

            let pattern = #"data-hls-manifest="([^"]+)""#
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
                  let range = Range(match.range(at: 1), in: html) else {
                return nil
            }

            return URL(string: String(html[range]))
        } catch {
            return nil
        }
    }
}

final class StreamPreviewViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var isReady = false

    private var statusObserver: NSKeyValueObservation?
    private var loadTask: Task<Void, Never>?

    func setupPlayer(for channel: Channel) {
        loadTask?.cancel()
        stop()

        loadTask = Task { [weak self] in
            guard let self else {
                return
            }

            guard let item = await StreamPlaybackFactory.makePlayerItem(for: channel),
                  !Task.isCancelled else {
                await MainActor.run {
                    self.isReady = false
                    self.player = nil
                }
                return
            }

            await MainActor.run {
                self.statusObserver = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
                    DispatchQueue.main.async {
                        self?.isReady = item.status == .readyToPlay
                    }
                }

                let player = AVPlayer(playerItem: item)
                player.isMuted = true
                player.play()

                self.player?.pause()
                self.player = player
            }
        }
    }

    func stop() {
        loadTask?.cancel()
        loadTask = nil
        player?.pause()
        player = nil
        isReady = false
        statusObserver = nil
    }

    deinit {
        stop()
    }
}

struct StreamPreviewSurfaceView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> StreamPlayerContainerView {
        let view = StreamPlayerContainerView()
        view.playerLayer.videoGravity = .resizeAspectFill
        view.playerLayer.player = player
        return view
    }

    func updateUIView(_ uiView: StreamPlayerContainerView, context: Context) {
        uiView.playerLayer.player = player
    }
}

final class StreamPlayerContainerView: UIView {
    override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }

    var playerLayer: AVPlayerLayer {
        layer as! AVPlayerLayer
    }
}
