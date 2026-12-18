//
//  Item.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/14/26.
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
