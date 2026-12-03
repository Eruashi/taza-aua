import SwiftUI
import SwiftData
import UserNotifications

/// Экраны 10–12 прототипа: подробности одного дня для выбранного человека.
struct DayDetailView: View {
    let day: DayForecast
    let person: Person?
    @State private var showsAQI = false        // показать или скрыть цифры — только на экране

    private var threshold: Int { person?.sensitivity.threshold ?? Sensitivity.adult.threshold }
    private var profile: String { person?.sensitivity.rawValue ?? Sensitivity.adult.rawValue }

    var body: some View {
        let v = day.verdict(for: threshold)
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: v.symbol)
                        .font(.title)
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(v.color, in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(v.title)
                            .font(.title2.bold())
                        Text("\(day.summary(for: threshold)). Совет для: \(person?.name ?? "Я")")
                            .font(.subheadline)
                            .foregroundStyle(.primary)   // на цветном фоне серый текст бледный
                    }
                }
                .padding(.vertical, 6)
                .listRowBackground(v.color.opacity(0.14))
            }

            // Неделя 13: на красном дне сразу ответ «а когда тогда?» (замечание Ержана)
            if day.bestTime(for: threshold) == nil, let next = day.nextGoodDay(for: threshold),
               let window = HourForecast.bestWindow(next.hours, threshold: threshold) {
                Section("Когда тогда?") {
                    NavigationLink {
                        DayDetailView(day: next, person: person)
                    } label: {
                        Label("Ближайший хороший день — \(next.weekday.lowercased()), \(next.date), \(window.start)–\(window.end)",
                              systemImage: "arrow.forward.circle")
                    }
                    .accessibilityIdentifier("next-good-day")
                }
                ReminderBlock(day: next, times: goodTimes(next))
            }

            Section("По часам") {
                ForEach(day.hours) { hour in
                    let hv = hour.verdict(for: threshold)
                    HStack(spacing: 12) {
                        Text(hour.time)
                            .font(.body.monospacedDigit().weight(.semibold))
                            .frame(width: 56, alignment: .leading)
                        Circle()
                            .fill(hv.color)
                            .frame(width: 10, height: 10)
                            .accessibilityHidden(true)
                        Text(hv.title)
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
                    Text("Максимум за день — AQI \(day.maxAQI). Порог для профиля «\(profile)» — AQI \(threshold). Данные: пост РГП «Казгидромет».")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if day.bestTime(for: threshold) != nil {
                ReminderBlock(day: day, times: goodTimes(day))
            }
        }
        .navigationTitle(day.key)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Часы, в которые этому человеку лучше всего гулять в этот день.
    private func goodTimes(_ d: DayForecast) -> [String] {
        let best = d.verdict(for: threshold)
        return d.hours.filter { $0.verdict(for: threshold) == best }.map(\.time)
    }
}

/// Кнопка «Напомнить» и подтверждение: на какой день, во сколько, придёт ли уведомление.
struct ReminderBlock: View {
    let day: DayForecast
    let times: [String]
    @Query private var reminders: [Reminder]
    @Environment(\.modelContext) private var context
    @State private var allowed: Bool?          // nil — ещё не спрашивали

    private var reminder: Reminder? { reminders.first { $0.dayKey == day.key } }

    var body: some View {
        Section {
            if let r = reminder {
                Button {} label: {
                    Label("Напоминание на \(r.time) поставлено", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(.gray).disabled(true)
                .accessibilityIdentifier("remind-button")
                .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
            } else {
                Button { Task { await create() } } label: {
                    Label("Напомнить: \(day.weekday.lowercased()), \(times.first ?? "")", systemImage: "bell")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("remind-button")
                .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
            }
        }
        if let r = reminder {
            Section {
                Label("\(day.weekday), \(day.date), в \(r.time)", systemImage: "calendar.badge.clock")
                    .accessibilityIdentifier("reminder-date")
                Picker("Время", selection: Binding(get: { r.time }, set: { r.time = $0; try? context.save(); Task { await schedule(r) } })) {
                    ForEach(times, id: \.self) { Text($0).tag($0) }
                }
                .accessibilityIdentifier("reminder-time")
                if allowed == false {
                    Label("Уведомления запрещены — напоминание не придёт", systemImage: "bell.slash")
                        .foregroundStyle(.red)
                    Button("Открыть настройки") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                }
                Button("Отменить напоминание", role: .destructive) {
                    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [day.key])
                    context.delete(r); try? context.save()
                }
                .accessibilityIdentifier("cancel-reminder")
            } header: {
                Text("Напоминание")
            } footer: {
                Text(allowed == false ? "Разрешите уведомления в Настройках → Taza Aua."
                                      : "Только на этот день. Телефон пришлёт уведомление в выбранное время.")
            }
            .task { allowed = await Self.isAllowed() }
        }
    }

    private func create() async {
        // системный запрос появляется один раз — при первом напоминании
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        let r = Reminder(dayKey: day.key, time: times.first ?? "12:00")
        context.insert(r)
        try? context.save()   // сразу на диск, иначе после перезапуска напоминание пропадает
        allowed = granted
        await schedule(r)
    }

    private func schedule(_ r: Reminder) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [day.key])
        let content = UNMutableNotificationContent()
        content.title = "Можно гулять"
        content.body = "\(day.weekday), \(r.time): воздух подходит для прогулки."
        let parts = r.time.split(separator: ":").compactMap { Int($0) }
        var when = DateComponents(); when.month = 11; when.day = day.day
        when.hour = parts.first; when.minute = parts.count > 1 ? parts[1] : 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: day.key, content: content, trigger: trigger))
    }

    static func isAllowed() async -> Bool {
        let s = await UNUserNotificationCenter.current().notificationSettings()
        return s.authorizationStatus == .authorized || s.authorizationStatus == .provisional
    }
}

#Preview {
    NavigationStack {
        DayDetailView(day: DayForecast.samples[2], person: nil)
    }
    .modelContainer(for: [Person.self, Reminder.self], inMemory: true)
}
