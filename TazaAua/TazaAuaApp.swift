import SwiftUI

@main
struct TazaAuaApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                ForecastListView()
                    .tabItem { Label("Прогноз", systemImage: "calendar") }
                PeopleListView()
                    .tabItem { Label("Для кого", systemImage: "person.2") }
            }
        }
    }
}
