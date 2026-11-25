import SwiftUI

/// Экран 9 прототипа «Прогноз»: список следующих дней.
struct ForecastListView: View {
    let days: [DayForecast] = DayForecast.samples
    let today: [HourForecast] = HourForecast.today

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.title2)
                            .foregroundStyle(Verdict.canWalk.color)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Станет лучше сегодня")
                                .font(.headline)
                            Text("С 14:00 до 18:00 можно гулять")
                                .font(.subheadline)
                                .foregroundStyle(.primary)   // на зелёном фоне серый текст был слишком бледным
                        }
                    }
                    .listRowBackground(Verdict.canWalk.color.opacity(0.14))
                } header: {
                    Label("Алмалинский р-н · для ребёнка", systemImage: "mappin.and.ellipse")
                        .textCase(nil)
                }

                Section("Сегодня по часам") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(today) { hour in
                                VStack(spacing: 6) {
                                    Text(hour.time).font(.footnote.weight(.semibold))
                                    Circle().fill(hour.verdict.color).frame(width: 10, height: 10)
                                    Text(hour.verdict.shortTitle).font(.caption)
                                }
                                .frame(minWidth: 62, minHeight: 74)   // растёт вместе с крупным шрифтом
                                .padding(.horizontal, 2)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("\(hour.time): \(hour.verdict.title)")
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
                            DayDetailView(day: day)
                        } label: {
                            DayRow(day: day)
                        }
                        .accessibilityIdentifier("row-\(day.weekday)")
                    }
                }
            }
            .navigationTitle("Прогноз")
        }
    }
}

/// Строка списка: цветная точка, день и вердикт словом.
struct DayRow: View {
    let day: DayForecast

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(day.verdict.color)
                .frame(width: 12, height: 12)
                .accessibilityHidden(true)   // цвет дублирует слово-вердикт
            VStack(alignment: .leading, spacing: 2) {
                Text("\(day.weekday), \(day.date)")
                    .font(.headline)
                Text(day.verdict.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ForecastListView()
}
