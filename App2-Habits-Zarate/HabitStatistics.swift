//
//  HabitStatistics.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/11/25.
//

import Foundation


struct HabitStatistics {
    let habit: Habit
    let userCounts: [UserCount]
}

extension HabitStatistics: Codable {}
