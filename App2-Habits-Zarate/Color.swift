//
//  Color.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/8/25.
//

import UIKit

struct Color {
    let hue: Double
    let saturation: Double
    let brightness: Double
}

extension Color: Codable {
    enum CodingKeys: String, CodingKey {
        case hue = "h"
        case saturation = "s"
        case brightness = "b"
    }
}

extension Color {
    var uiColor: UIColor {
        let adjustedSaturation = CGFloat(saturation * 0.80)
        let adjustedBrightness = CGFloat(brightness * 0.95)
        return UIColor(hue: CGFloat(hue), saturation: adjustedSaturation, brightness: adjustedBrightness, alpha: 1)
    }
}
