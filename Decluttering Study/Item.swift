//
//  Item.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
