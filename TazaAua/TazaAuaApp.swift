import SwiftUI
import SwiftData

@main
struct TazaAuaApp: App {
    /// Хранилище SwiftData. Аргумент запуска -resetData (только для UI-тестов)
    /// очищает данные, чтобы каждый тест начинался с одинакового состояния.
    let container: ModelContainer = {
        let container = try! ModelContainer(for: Person.self, Reminder.self)
        if CommandLine.arguments.contains("-resetData") {
            let context = ModelContext(container)
            try? context.delete(model: Person.self)
            try? context.delete(model: Reminder.self)
            try? context.save()
            UserDefaults.standard.removeObject(forKey: "selectedPerson")
        }
        return container
    }()

    var body: some Scene {
        WindowGroup {
            TabView {
                ForecastListView()
                    .tabItem { Label("Прогноз", systemImage: "calendar") }
                PeopleListView()
                    .tabItem { Label("Для кого", systemImage: "person.2") }
            }
        }
        .modelContainer(container)
    }
}
