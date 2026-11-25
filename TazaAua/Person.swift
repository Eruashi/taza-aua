import SwiftUI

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

/// Человек, за которого пользователь проверяет воздух.
struct Person: Identifiable {
    let id = UUID()
    var name: String
    var sensitivity: Sensitivity
    var district: String
    var notify: Bool
}

extension Person {
    static let samples: [Person] = [
        Person(name: "Я", sensitivity: .adult, district: "Алмалинский", notify: false)
    ]
}
