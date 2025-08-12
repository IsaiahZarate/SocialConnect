//
//  UserCount.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/11/25.
//

import Foundation

struct UserCount {
    let user: User
    let count: Int
}

extension UserCount: Codable {}

extension UserCount: Hashable {}
