import SwiftUI

/// Вердикт — то, что пользователь видит вместо цифры AQI.
enum Verdict {
    case canWalk      // «Можно гулять»
    case limitTime    // «Сократите время на улице»
    case stayHome     // «Оставайтесь дома»

    var title: String {
        switch self {
        case .canWalk:   return "Можно гулять"
        case .limitTime: return "Сократите время"
        case .stayHome:  return "Оставайтесь дома"
        }
    }

    /// Короткая подпись для ячейки почасовой шкалы.
    var shortTitle: String {
        switch self {
        case .canWalk:   return "Можно"
        case .limitTime: return "Меньше"
        case .stayHome:  return "Дома"
        }
    }

    var color: Color {
        switch self {
        case .canWalk:   return Color(red: 0.18, green: 0.62, blue: 0.36)
        case .limitTime: return Color(red: 0.88, green: 0.54, blue: 0.00)
        case .stayHome:  return Color(red: 0.84, green: 0.27, blue: 0.27)
        }
    }

    var symbol: String {
        switch self {
        case .canWalk:   return "figure.walk"
        case .limitTime: return "clock"
        case .stayHome:  return "house.fill"
        }
    }
}

/// Прогноз на один час внутри дня.
struct HourForecast: Identifiable {
    let id = UUID()
    let time: String      // «11:00»
    let verdict: Verdict
}

extension HourForecast {
    /// Сегодня по часам — для шкалы на экране «Прогноз».
    static let today: [HourForecast] = [
        .init(time: "08:00", verdict: .stayHome), .init(time: "11:00", verdict: .limitTime),
        .init(time: "14:00", verdict: .canWalk), .init(time: "17:00", verdict: .canWalk),
        .init(time: "20:00", verdict: .limitTime), .init(time: "23:00", verdict: .stayHome)
    ]
}

/// Одна запись списка «Следующие дни» — то, что меняется от строки к строке.
struct DayForecast: Identifiable {
    let id = UUID()
    let weekday: String       // «Четверг»
    let date: String          // «5 ноября»
    let verdict: Verdict      // главный ответ дня
    let summary: String       // подпись под вердиктом
    let bestTime: String?     // лучшее время для прогулки, если оно есть
    let maxAQI: Int           // максимальный AQI за день (пост Казгидромета)
    let hours: [HourForecast]
}

extension DayForecast {
    /// Учебные записи: Алмалинский район, профиль «Ребёнок», ноябрь 2026.
    static let samples: [DayForecast] = [
        DayForecast(weekday: "Среда", date: "4 ноября", verdict: .limitTime,
                    summary: "Короткая прогулка — только днём",
                    bestTime: "12:00–15:00", maxAQI: 148,
                    hours: [.init(time: "08:00", verdict: .stayHome), .init(time: "12:00", verdict: .limitTime),
                            .init(time: "15:00", verdict: .limitTime), .init(time: "19:00", verdict: .stayHome)]),
        DayForecast(weekday: "Четверг", date: "5 ноября", verdict: .canWalk,
                    summary: "Ветер с гор разгонит смог — лучший день недели для прогулки с ребёнком",
                    bestTime: "11:00–18:00", maxAQI: 64,
                    hours: [.init(time: "08:00", verdict: .limitTime), .init(time: "11:00", verdict: .canWalk),
                            .init(time: "14:00", verdict: .canWalk), .init(time: "18:00", verdict: .limitTime)]),
        DayForecast(weekday: "Пятница", date: "6 ноября", verdict: .stayHome,
                    summary: "Весь день опасно для ребёнка",
                    bestTime: nil, maxAQI: 187,
                    hours: [.init(time: "08:00", verdict: .stayHome), .init(time: "12:00", verdict: .stayHome),
                            .init(time: "15:00", verdict: .limitTime), .init(time: "19:00", verdict: .stayHome)]),
        DayForecast(weekday: "Суббота", date: "7 ноября", verdict: .canWalk,
                    summary: "Можно гулять",
                    bestTime: "10:00–19:00", maxAQI: 52,
                    hours: [.init(time: "08:00", verdict: .canWalk), .init(time: "12:00", verdict: .canWalk),
                            .init(time: "16:00", verdict: .canWalk), .init(time: "20:00", verdict: .limitTime)])
    ]
}
