import SwiftUI
import SwiftData

/// Экраны 10–12 прототипа: подробности одного дня.
struct DayDetailView: View {
    let day: DayForecast
    @Query private var reminders: [Reminder]   // напоминания из SwiftData
    @Environment(\.modelContext) private var context
    @State private var showsAQI = false        // показать или скрыть цифры — только на экране

    private var dayKey: String { "\(day.weekday), \(day.date)" }
    private var isReminderSet: Bool { reminders.contains { $0.dayKey == dayKey } }

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: day.verdict.symbol)
                        .font(.title)
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(day.verdict.color, in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(day.verdict.title)
                            .font(.title2.bold())
                        Text(day.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
                .listRowBackground(day.verdict.color.opacity(0.14))
            }

            Section("По часам") {
                ForEach(day.hours) { hour in
                    HStack(spacing: 12) {
                        Text(hour.time)
                            .font(.body.monospacedDigit().weight(.semibold))
                            .frame(width: 56, alignment: .leading)
                        Circle()
                            .fill(hour.verdict.color)
                            .frame(width: 10, height: 10)
                            .accessibilityHidden(true)
                        Text(hour.verdict.title)
                    }
                }
            }

            Section {
                Button {
                    withAnimation { showsAQI.toggle() }
                } label: {
                    Label(showsAQI ? "Скрыть цифры" : "Почему такой совет?",
                          systemImage: showsAQI ? "chevron.up" : "info.circle")
                }
                .accessibilityIdentifier("toggle-aqi")
                if showsAQI {
                    Text("Максимум за день — AQI \(day.maxAQI). Порог для профиля «Ребёнок» — AQI 100. Данные: пост РГП «Казгидромет».")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if let bestTime = day.bestTime {
                let start = String(bestTime.prefix(5))
                Section {
                    Button {
                        context.insert(Reminder(dayKey: dayKey, time: start))
                        try? context.save()   // сразу на диск, иначе после перезапуска напоминание пропадает
                    } label: {
                        Label(isReminderSet ? "Напоминание на \(start) поставлено" : "Напомнить о прогулке в \(start)",
                              systemImage: isReminderSet ? "checkmark.circle.fill" : "bell")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isReminderSet ? .gray : .accentColor)
                    .disabled(isReminderSet)
                    .accessibilityIdentifier("remind-button")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
            }
        }
        .navigationTitle("\(day.weekday), \(day.date)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DayDetailView(day: DayForecast.samples[1])
    }
    .modelContainer(for: [Person.self, Reminder.self], inMemory: true)
}
