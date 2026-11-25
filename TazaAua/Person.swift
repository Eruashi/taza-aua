import SwiftUI
import SwiftData

/// Насколько человек чувствителен к смогу — от этого зависит порог совета.
enum Sensitivity: String, CaseIterable, Identifiable {
    case child = "Ребёнок"
    case pressure = "Давление или астма"
    case senior = "65 лет и старше"
    case sport = "Спорт на улице"
    case adult = "Взрослый без ограничений"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .child:    return "figure.and.child.holdinghands"
        case .pressure: return "heart.text.square"
        case .senior:   return "figure.walk.motion"
        case .sport:    return "figure.run"
        case .adult:    return "person"
        }
    }

    /// Порог AQI, выше которого совет становится строже.
    var threshold: Int {
        switch self {
        case .child, .pressure, .senior: return 100
        case .sport:                     return 80
        case .adult:                     return 150
        }
    }
}

/// Районы Алматы для выбора вручную.
enum Districts {
    static let all = ["Алатауский", "Алмалинский", "Ауэзовский", "Бостандыкский",
                      "Жетысуский", "Медеуский", "Наурызбайский", "Турксибский"]
}

/// Человек, за которого пользователь проверяет воздух. Хранится в SwiftData.
@Model
final class Person {
    var name: String
    var sensitivityRaw: String      // Sensitivity.rawValue — enum в SwiftData храним строкой
    var district: String
    var notify: Bool
    var createdAt: Date

    init(name: String, sensitivity: Sensitivity, district: String, notify: Bool, createdAt: Date = .now) {
        self.name = name
        self.sensitivityRaw = sensitivity.rawValue
        self.district = district
        self.notify = notify
        self.createdAt = createdAt
    }

    var sensitivity: Sensitivity { Sensitivity(rawValue: sensitivityRaw) ?? .adult }
}

/// Напоминание о прогулке на конкретный день. Хранится в SwiftData.
@Model
final class Reminder {
    var dayKey: String       // «Четверг, 5 ноября»
    var time: String         // «11:00»
    var createdAt: Date

    init(dayKey: String, time: String, createdAt: Date = .now) {
        self.dayKey = dayKey
        self.time = time
        self.createdAt = createdAt
    }
}
