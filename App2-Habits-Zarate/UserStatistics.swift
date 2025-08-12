//
//  UserStatistics.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/11/25.
//

import Foundation

struct UserStatistics {
    let user: User
    let habitCounts: [HabitCount]
}

extension UserStatistics: Codable {}
