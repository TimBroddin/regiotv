//
//  Channel.swift
//  RegioTV
//
//  Created by Tim Broddin on 09/07/2025.
//

import Foundation
import SwiftData

@Model
final class Channel {
    var name: String
    var logoURL: String
    var streamURL: String
    var id: UUID
    
    init(name: String, logoURL: String, streamURL: String) {
        self.name = name
        self.logoURL = logoURL
        self.streamURL = streamURL
        self.id = UUID()
    }
}

extension Channel: Identifiable {}
