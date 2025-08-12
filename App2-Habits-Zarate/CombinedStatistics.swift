//
//  CombinedStatistics.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/12/25.
//

import Foundation

struct CombinedStatistics {
    let userStatistics: [UserStatistics]
    let habitStatistics: [HabitStatistics]
}

extension CombinedStatistics: Codable {}
