//
//  APIService.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/8/25.
//

import UIKit

struct HabitRequest: APIRequest {
    typealias Response = [String: Habit]
    
    var habitName: String?
    
    var path: String { "/habits" }
    
    var queryItems: [URLQueryItem]? {
        if let habitName = habitName {
            return [URLQueryItem(name: "habitName", value: habitName)]
        }
        return nil
    }
    
    var postData: Data? { nil }
}

struct UserRequest: APIRequest {
    typealias Response = [String: User]
    
    var path: String { "/users" }
    var queryItems: [URLQueryItem]? { nil }
    var postData: Data? { nil }
}

struct HabitStatisticsRequest: APIRequest {
    typealias Response = [HabitStatistics]
    
    var habitNames: [String]?
    
    var path: String { "/habitStats" }
    
    var queryItems: [URLQueryItem]? {
        if let habitNames = habitNames {
            return [URLQueryItem(name: "names", value: habitNames.joined(separator: ","))]
        } else {
            return nil
        }
    }

    var postData: Data? { nil }
}

struct UserStatisticsRequest: APIRequest {
    typealias Response = [UserStatistics]
    
    var userIDs: [String]?
    
    var path: String { "/userStats" }
    
    var queryItems: [URLQueryItem]? {
        if let userIDs = userIDs {
            return [URLQueryItem(name: "ids", value: userIDs.joined(separator: ","))]
        } else {
            return nil
        }
    }
    var postData: Data? { nil } // MIGHT BE WRONG

}

struct HabitLeadStatisticsRequest: APIRequest {
    typealias Response = UserStatistics
    
    var userID: String
    
    var path: String { "/userLeadingStats/\(userID)" }
    
    var postData: Data? { nil } // MIGHT BE WRONG

}

struct ImageRequest: APIRequest {
    typealias Response = UIImage
    
    var imageID: String
    
    var path: String { "/images/" + imageID }
    
    var postData: Data? { nil }
}

struct LogHabitRequest: APIRequest {
    typealias Response = Void
    
    var loggedHabit: LoggedHabit
    
    var path: String { "/loggedHabit" }
    
    var postData: Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try! encoder.encode(loggedHabit)
    }
}

struct CombinedStatisticsRequest: APIRequest {
    typealias Response = CombinedStatistics
    
    var path: String { "/combinedStats" }
    
    var queryItems: [URLQueryItem]? { nil }
    var postData: Data? { nil }
}


extension APIRequest {
    func send() async throws -> Void {
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIRequestError.requestFailed
        }
    }
}

