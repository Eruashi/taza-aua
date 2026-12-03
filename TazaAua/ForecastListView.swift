import SwiftUI
import SwiftData

/// Экран 9 прототипа «Прогноз»: совет для выбранного человека и список следующих дней.
struct ForecastListView: View {
    let days: [DayForecast] = DayForecast.samples
    let today: [HourForecast] = HourForecast.today

    @Query(sort: \Person.createdAt) private var people: [Person]
    /// Неделя 13: кого сейчас проверяем. Новый человек выбирается сразу после добавления.
    @AppStorage("selectedPerson") private var selectedName = ""

    private var person: Person? { people.first { $0.name == selectedName } ?? people.first }
    private var threshold: Int { person?.sensitivity.threshold ?? Sensitivity.adult.threshold }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    banner
                } header: {
                    forWhomMenu
                }

                Section("Сегодня по часам") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(today) { hour in
                                let v = hour.verdict(for: threshold)
                                VStack(spacing: 6) {
                                    Text(hour.time).font(.footnote.weight(.semibold))
                                    Circle().fill(v.color).frame(width: 10, height: 10)
                                    Text(v.shortTitle).font(.caption)
                                }
                                .frame(minWidth: 62, minHeight: 74)   // растёт вместе с крупным шрифтом
                                .padding(.horizontal, 2)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("\(hour.time): \(v.title)")
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                Section("Следующие дни") {
                    ForEach(days) { day in
                        NavigationLink {
                            DayDetailView(day: day, person: person)
                        } label: {
                            DayRow(day: day, threshold: threshold)
                        }
                        .accessibilityIdentifier("row-\(day.weekday)")
                    }
                }
            }
            .navigationTitle("Прогноз")
        }
    }

    /// Совет на сегодня — пересчитывается по порогу выбранного человека.
    private var banner: some View {
        let w = HourForecast.bestWindow(today, threshold: threshold)
        let v = w?.verdict ?? .stayHome
        return HStack(spacing: 12) {
            Image(systemName: v.symbol)
                .font(.title2)
                .foregroundStyle(v.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(w == nil ? "Сегодня лучше дома" : "Сегодня: \(v.title.lowercased())")
                    .font(.headline)
                Text(w.map { "С \($0.start) до \($0.end)" } ?? "Смотрите ближайший хороший день ниже")
                    .font(.subheadline)
                    .foregroundStyle(.primary)   // на цветном фоне серый текст был слишком бледным
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("today-banner")
        .listRowBackground(v.color.opacity(0.14))
    }

    /// Переключатель «для кого» прямо на главной (раньше здесь была неизменная надпись «для ребёнка»).
    private var forWhomMenu: some View {
        Menu {
            ForEach(people) { p in
                Button {
                    selectedName = p.name
                } label: {
                    Label("\(p.name) — \(p.sensitivity.rawValue)", systemImage: p.sensitivity.symbol)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: person?.sensitivity.symbol ?? "person")
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Совет для: \(person?.name ?? "Я")")
                        .font(.subheadline.weight(.semibold))
                    Text("\(person?.sensitivity.rawValue ?? "Взрослый") · \(person?.district ?? "Алмалинский") р-н")
                        .font(.caption)
                }
                Image(systemName: "chevron.down").font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentColor)
            }
            .foregroundStyle(.primary)   // синий мелкий текст на сером фоне не проходил по контрасту
            .frame(minHeight: 44)
        }
        .textCase(nil)
        .accessibilityLabel("Совет для: \(person?.name ?? "Я"), \(person?.sensitivity.rawValue ?? ""). Сменить человека")
        .accessibilityIdentifier("for-whom")
    }
}

/// Строка списка: цветная точка, день и вердикт словом.
struct DayRow: View {
    let day: DayForecast
    let threshold: Int

    var body: some View {
        let v = day.verdict(for: threshold)
        HStack(spacing: 12) {
            Circle()
                .fill(v.color)
                .frame(width: 12, height: 12)
                .accessibilityHidden(true)   // цвет дублирует слово-вердикт
            VStack(alignment: .leading, spacing: 2) {
                Text("\(day.weekday), \(day.date)")
                    .font(.headline)
                Text(day.summary(for: threshold))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ForecastListView()
        .modelContainer(for: [Person.self, Reminder.self], inMemory: true)
}
