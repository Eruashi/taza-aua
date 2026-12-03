import SwiftUI

/// Вердикт — то, что пользователь видит вместо цифры AQI.
enum Verdict: Int, Comparable {
    case stayHome = 0   // «Оставайтесь дома»
    case limitTime = 1  // «Сократите время на улице»
    case canWalk = 2    // «Можно гулять»

    static func < (a: Verdict, b: Verdict) -> Bool { a.rawValue < b.rawValue }

    /// Неделя 13: вердикт считается по порогу конкретного человека, а не один на всех
    /// (замечание Гульнары: «Я добавила маму, а совет всё про ребёнка»).
    init(aqi: Int, threshold: Int) {
        if aqi <= threshold { self = .canWalk }
        else if aqi <= threshold * 3 / 2 { self = .limitTime }
        else { self = .stayHome }
    }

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

/// Прогноз на один час: время и AQI (пост Казгидромета).
struct HourForecast: Identifiable {
    let id = UUID()
    let time: String      // «11:00»
    let aqi: Int

    func verdict(for threshold: Int) -> Verdict { Verdict(aqi: aqi, threshold: threshold) }
}

extension HourForecast {
    /// Сегодня по часам — для шкалы на экране «Прогноз».
    static let today: [HourForecast] = [
        .init(time: "08:00", aqi: 170), .init(time: "11:00", aqi: 125),
        .init(time: "14:00", aqi: 72),  .init(time: "17:00", aqi: 92),
        .init(time: "20:00", aqi: 130), .init(time: "23:00", aqi: 165)
    ]

    /// Окно «с … до …» из лучших часов; nil — гулять нельзя ни в какой час.
    static func bestWindow(_ hours: [HourForecast], threshold: Int) -> (start: String, end: String, verdict: Verdict)? {
        guard let best = hours.map({ $0.verdict(for: threshold) }).max(), best != .stayHome else { return nil }
        let idx = hours.indices.filter { hours[$0].verdict(for: threshold) == best }
        let first = idx.first!, last = idx.last!
        let end = last + 1 < hours.count ? hours[last + 1].time : hours[last].time
        return (hours[first].time, end, best)
    }
}

/// Один день списка «Следующие дни».
struct DayForecast: Identifiable {
    let id = UUID()
    let weekday: String       // «Четверг»
    let date: String          // «5 ноября»
    let day: Int              // число месяца — для уведомления
    let hours: [HourForecast]

    var key: String { "\(weekday), \(date)" }
    var maxAQI: Int { hours.map(\.aqi).max() ?? 0 }

    func verdict(for threshold: Int) -> Verdict {
        HourForecast.bestWindow(hours, threshold: threshold)?.verdict ?? .stayHome
    }

    func bestTime(for threshold: Int) -> String? {
        HourForecast.bestWindow(hours, threshold: threshold).map { "\($0.start)–\($0.end)" }
    }

    func summary(for threshold: Int) -> String {
        guard let w = HourForecast.bestWindow(hours, threshold: threshold) else { return "Весь день опасно" }
        return w.verdict == .canWalk ? "Можно гулять с \(w.start) до \(w.end)"
                                     : "Только короткая прогулка, \(w.start)–\(w.end)"
    }

    /// Ближайший следующий день, когда этому человеку можно гулять (ответ Ержану «А когда тогда?»).
    func nextGoodDay(for threshold: Int) -> DayForecast? {
        let all = DayForecast.samples
        guard let i = all.firstIndex(where: { $0.key == key }) else { return nil }
        return (Array(all[(i + 1)...]) + Array(all[..<i])).first { $0.verdict(for: threshold) == .canWalk }
    }
}

extension DayForecast {
    /// Учебные данные: Алмалинский район, ноябрь 2026, AQI по часам.
    static let samples: [DayForecast] = [
        DayForecast(weekday: "Среда", date: "4 ноября", day: 4,
                    hours: [.init(time: "08:00", aqi: 175), .init(time: "12:00", aqi: 135),
                            .init(time: "15:00", aqi: 140), .init(time: "19:00", aqi: 168)]),
        DayForecast(weekday: "Четверг", date: "5 ноября", day: 5,
                    hours: [.init(time: "08:00", aqi: 118), .init(time: "11:00", aqi: 64),
                            .init(time: "14:00", aqi: 58),  .init(time: "18:00", aqi: 112)]),
        DayForecast(weekday: "Пятница", date: "6 ноября", day: 6,
                    hours: [.init(time: "08:00", aqi: 187), .init(time: "12:00", aqi: 172),
                            .init(time: "15:00", aqi: 158), .init(time: "19:00", aqi: 181)]),
        DayForecast(weekday: "Суббота", date: "7 ноября", day: 7,
                    hours: [.init(time: "08:00", aqi: 92), .init(time: "12:00", aqi: 52),
                            .init(time: "16:00", aqi: 60), .init(time: "20:00", aqi: 104)])
    ]
}
