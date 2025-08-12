//
//  LoggedHabit.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/12/25.
//

import Foundation

struct LoggedHabit {
    let userID: String
    let habitName: String
    let timestamp: Date
}

extension LoggedHabit: Codable { }
