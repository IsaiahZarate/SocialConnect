//
//  HabitCount.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/11/25.
//

import Foundation

struct HabitCount {
    let habit: Habit
    let count: Int
}

extension HabitCount: Codable {}

extension HabitCount: Identifiable {
    var id: String {
        habit.id
    }
}

extension HabitCount: Equatable {
    static func ==(_ lhs: HabitCount, _ rhs: HabitCount) -> Bool {
        return lhs.habit == rhs.habit
    }
}
