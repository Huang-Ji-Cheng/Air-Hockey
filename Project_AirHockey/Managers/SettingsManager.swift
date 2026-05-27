//
//  SettingsManager.swift
//  Project_AirHockey
//
//  Created by ATK on 18/05/2026.
//

import SpriteKit

final class SettingsManager {

    static let shared = SettingsManager()

    struct PaddleColor {
        let name: String
        let color: SKColor
    }

    let paddleColors: [PaddleColor] = [
        PaddleColor(name: "Red", color: SKColor(red: 238/255, green: 83/255, blue: 80/255, alpha: 1)),
        PaddleColor(name: "Green", color: SKColor(red: 111/255, green: 199/255, blue: 93/255, alpha: 1)),
        PaddleColor(name: "Yellow", color: SKColor(red: 248/255, green: 238/255, blue: 62/255, alpha: 1)),
        PaddleColor(name: "Blue", color: SKColor(red: 93/255, green: 198/255, blue: 232/255, alpha: 1)),
        PaddleColor(name: "Pink", color: SKColor(red: 222/255, green: 103/255, blue: 211/255, alpha: 1))
    ]

    var isSoundEnabled: Bool {
        get {
            UserDefaults.standard.object(forKey: Keys.soundEnabled) as? Bool ?? true
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.soundEnabled)
        }
    }

    var playerOneColorIndex: Int {
        get {
            normalizedColorIndex(UserDefaults.standard.integer(forKey: Keys.playerOneColorIndex))
        }
        set {
            UserDefaults.standard.set(normalizedColorIndex(newValue), forKey: Keys.playerOneColorIndex)
        }
    }

    var playerTwoColorIndex: Int {
        get {
            if UserDefaults.standard.object(forKey: Keys.playerTwoColorIndex) == nil {
                return 1
            }

            return normalizedColorIndex(UserDefaults.standard.integer(forKey: Keys.playerTwoColorIndex))
        }
        set {
            UserDefaults.standard.set(normalizedColorIndex(newValue), forKey: Keys.playerTwoColorIndex)
        }
    }

    var playerOneColor: SKColor {
        paddleColors[playerOneColorIndex].color
    }

    var playerTwoColor: SKColor {
        paddleColors[playerTwoColorIndex].color
    }

    private init() {}

    private func normalizedColorIndex(_ index: Int) -> Int {
        min(max(index, 0), paddleColors.count - 1)
    }

    private enum Keys {
        static let soundEnabled = "settings.soundEnabled"
        static let playerOneColorIndex = "settings.playerOneColorIndex"
        static let playerTwoColorIndex = "settings.playerTwoColorIndex"
    }
}
