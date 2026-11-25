import SwiftUI

/// Вкладка «Для кого»: люди, за которых пользователь проверяет воздух.
struct PeopleListView: View {
    @State private var people: [Person] = Person.samples
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(people) { person in
                        PersonRow(person: person)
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
                    people.append(newPerson)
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
                    .accessibilityLabel("Предупреждения включены")
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    PeopleListView()
}
