//
//  PhysicsCategory.swift
//  Project_AirHockey
//
//  Created by ATK on 18/05/2026.
//

import Foundation

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let puck: UInt32 = 1 << 0
    static let paddle: UInt32 = 1 << 1
    static let wall: UInt32 = 1 << 2
    static let goal: UInt32 = 1 << 3
}
