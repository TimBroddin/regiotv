//
//  SharedChannelData.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import Foundation
import UIKit

struct ChannelData {
    let name: String
    let region: String
    let logoURL: String
    let streamURL: String
    let gradientColors: [UIColor]
}

class SharedChannelProvider {
    static let shared = SharedChannelProvider()
    
    private init() {}
    
    let channels: [ChannelData] = [
        ChannelData(name: "AVS", region: "Aalst", logoURL: "avs", streamURL: "https://hls-origin01-avs.cdn01.rambla.be/main/adliveorigin-avs/_definst_/2bzwD9.smil/playlist.m3u8", gradientColors: [UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0), UIColor(red: 0.1, green: 0.2, blue: 0.6, alpha: 1.0)]),
        ChannelData(name: "ATV", region: "Antwerpen", logoURL: "atv", streamURL: "https://live.zendzend.com/mpegts/29375_107244/master_mpegts.m3u8", gradientColors: [UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0), UIColor(red: 0.6, green: 0.1, blue: 0.1, alpha: 1.0)]),
        ChannelData(name: "Focus", region: "Mechelen", logoURL: "focus", streamURL: " https://hls-origin01-focus-wtv.cdn01.rambla.be/main/adliveorigin-focus-wtv/_definst_/AQ5jzw.smil/playlist.m3u8", gradientColors: [UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0), UIColor(red: 0.1, green: 0.6, blue: 0.3, alpha: 1.0)]),
        ChannelData(name: "Ring", region: "Halle-Vilvoorde", logoURL: "ring", streamURL: "https://stream.a.zndznd.com/stream/8661899d-d2d2-4bb7-bd73-ea6a10c0db68/stream.m3u8", gradientColors: [UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0), UIColor(red: 0.6, green: 0.4, blue: 0.1, alpha: 1.0)]),
        ChannelData(name: "RobTV", region: "Leuven", logoURL: "robtv", streamURL: "https://live.zendzend.com/cmaf/29375_395477/master.m3u8", gradientColors: [UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0), UIColor(red: 0.4, green: 0.1, blue: 0.6, alpha: 1.0)]),
        ChannelData(name: "TVL", region: "Limburg", logoURL: "tvl", streamURL: "https://live.zendzend.com/cmaf/29375_395474/master.m3u8", gradientColors: [UIColor(red: 0.2, green: 0.8, blue: 0.8, alpha: 1.0), UIColor(red: 0.1, green: 0.6, blue: 0.6, alpha: 1.0)]),
        ChannelData(name: "TVO", region: "Oost-Vlaanderen", logoURL: "tvo", streamURL: "https://live.zendzend.com/cmaf/29375_399410/master.m3u8", gradientColors: [UIColor(red: 0.8, green: 0.4, blue: 0.2, alpha: 1.0), UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1.0)]),
        ChannelData(name: "WTV", region: "West-Vlaanderen", logoURL: "wtv", streamURL: "https://hls-origin01-focus-wtv.cdn01.rambla.be/main/adliveorigin-focus-wtv/_definst_/ALogzX.smil/playlist.m3u8", gradientColors: [UIColor(red: 0.4, green: 0.2, blue: 0.8, alpha: 1.0), UIColor(red: 0.3, green: 0.1, blue: 0.6, alpha: 1.0)])
    ]
    
    func channelByName(_ name: String) -> ChannelData? {
        return channels.first { $0.name == name }
    }
}
    
