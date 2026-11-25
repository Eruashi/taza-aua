import SwiftUI
import SwiftData

/// Вкладка «Для кого»: люди, за которых пользователь проверяет воздух.
struct PeopleListView: View {
    @Query(sort: \Person.createdAt) private var people: [Person]
    @Environment(\.modelContext) private var context
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(people) { person in
                        PersonRow(person: person)
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(people[i]) }
                        try? context.save()
                    }
                } footer: {
                    Text("Для каждого человека совет учитывает его чувствительность и район.")
                }
            }
            .navigationTitle("Для кого")
            .toolbar {
                Button {
                    isAdding = true
                } label: {
                    Label("Добавить", systemImage: "plus")
                }
                .accessibilityIdentifier("add-person")
            }
            .sheet(isPresented: $isAdding) {
                AddPersonView { newPerson in
                    context.insert(newPerson)
                    try? context.save()   // сохраняем сразу: автосохранение не успевает, если приложение закрыть
                }
            }
            .task {
                // первый запуск: в списке сразу есть сам пользователь
                if people.isEmpty {
                    context.insert(Person(name: "Я", sensitivity: .adult, district: "Алмалинский", notify: false))
                    try? context.save()
                }
            }
        }
    }
}

struct PersonRow: View {
    let person: Person

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: person.sensitivity.symbol)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(Color.accentColor, in: Circle())
                .accessibilityHidden(true)   // значок — украшение, смысл в тексте
            VStack(alignment: .leading, spacing: 2) {
                Text(person.name).font(.headline)
                Text("\(person.sensitivity.rawValue) · \(person.district) р-н")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if person.notify {
                Image(systemName: "bell.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        // VoiceOver читает строку целиком: «Даниал, Ребёнок, Бостандыкский район, предупреждения включены»
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(person.name), \(person.sensitivity.rawValue), \(person.district) район"
                            + (person.notify ? ", предупреждения включены" : ", предупреждения выключены"))
    }
}

#Preview {
    PeopleListView()
        .modelContainer(for: [Person.self, Reminder.self], inMemory: true)
}
