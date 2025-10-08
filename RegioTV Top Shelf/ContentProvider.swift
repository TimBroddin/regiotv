//
//  ContentProvider.swift
//  RegioTV Top Shelf
//
//  Created by Tim Broddin on 09/07/2025.
//

import Foundation
import TVServices
import UIKit

class ContentProvider: TVTopShelfContentProvider {
    
    override func loadTopShelfContent() async -> (any TVTopShelfContent)? {
        let items = SharedChannelProvider.shared.channels.compactMap { channel -> TVTopShelfSectionedItem? in
            let item = TVTopShelfSectionedItem(identifier: channel.name.lowercased())
            item.title = channel.name
            
            // Create composite image with gradient and logo
            if let compositeImage = createCompositeImage(for: channel) {
                // Save to temporary location
                let tempURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent("\(channel.name.lowercased())_composite.png")
                
                if let imageData = compositeImage.pngData() {
                    try? imageData.write(to: tempURL)
                    item.setImageURL(tempURL, for: .screenScale1x)
                    item.setImageURL(tempURL, for: .screenScale2x)
                }
            }
            
            // Set display properties for better appearance
            item.imageShape = .poster
            item.displayAction = TVTopShelfAction(url: URL(string: "regiotv://channel?name=\(channel.name)")!)
            
            // Create URL scheme to launch the app with the specific channel
            var urlComponents = URLComponents()
            urlComponents.scheme = "regiotv"
            urlComponents.host = "channel"
            urlComponents.queryItems = [URLQueryItem(name: "name", value: channel.name)]
            
            if let playURL = urlComponents.url {
                item.playAction = TVTopShelfAction(url: playURL)
            }
            
            return item
        }
        
        let section = TVTopShelfItemCollection(items: items)
        section.title = "Regionale Zenders"
        
        return TVTopShelfSectionedContent(sections: [section])
    }
    
    private func createCompositeImage(for channel: ChannelData) -> UIImage? {
        let size = CGSize(width: 400, height: 240) // 16:10 aspect ratio for poster
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // Create gradient background
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = channel.gradientColors.map { $0.cgColor }
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0.0, 1.0]) else {
            return nil
        }
        
        // Draw gradient
        context.drawLinearGradient(
            gradient,
            start: CGPoint(x: 0, y: 0),
            end: CGPoint(x: size.width, y: size.height),
            options: []
        )
        
        // Load and draw logo
        if let logoImage = loadChannelLogo(logoURL: channel.logoURL) {
            let logoSize = CGSize(width: size.width * 0.4, height: size.height * 0.4)
            let logoRect = CGRect(
                x: (size.width - logoSize.width) / 2,
                y: (size.height - logoSize.height) / 2,
                width: logoSize.width,
                height: logoSize.height
            )
            
            // Calculate aspect ratio to maintain logo proportions
            let logoAspectRatio = logoImage.size.width / logoImage.size.height
            let containerAspectRatio = logoSize.width / logoSize.height
            
            var finalLogoRect = logoRect
            
            if logoAspectRatio > containerAspectRatio {
                // Logo is wider - fit to width
                let scaledHeight = logoSize.width / logoAspectRatio
                finalLogoRect = CGRect(
                    x: logoRect.origin.x,
                    y: logoRect.origin.y + (logoRect.height - scaledHeight) / 2,
                    width: logoRect.width,
                    height: scaledHeight
                )
            } else {
                // Logo is taller - fit to height
                let scaledWidth = logoSize.height * logoAspectRatio
                finalLogoRect = CGRect(
                    x: logoRect.origin.x + (logoRect.width - scaledWidth) / 2,
                    y: logoRect.origin.y,
                    width: scaledWidth,
                    height: logoRect.height
                )
            }
            
            logoImage.draw(in: finalLogoRect)
        }
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    private func loadChannelLogo(logoURL: String) -> UIImage? {
        // Try multiple ways to find the image
        if let url = Bundle.main.url(forResource: "logos/\(logoURL)", withExtension: "png"),
           let imageData = try? Data(contentsOf: url) {
            return UIImage(data: imageData)
        } else if let url = Bundle.main.url(forResource: logoURL, withExtension: "png"),
                  let imageData = try? Data(contentsOf: url) {
            return UIImage(data: imageData)
        } else {
            // Try to construct path manually
            let bundlePath = Bundle.main.bundlePath
            let fullPath = "\(bundlePath)/logos/\(logoURL).png"
            if FileManager.default.fileExists(atPath: fullPath) {
                return UIImage(contentsOfFile: fullPath)
            }
        }
        
        return nil
    }
}
