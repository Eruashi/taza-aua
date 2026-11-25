import SwiftUI

/// Окно «Добавить человека» (слайд 2 прототипа «Для кого проверяем?»).
struct AddPersonView: View {
    var onSave: (Person) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var sensitivity: Sensitivity = .child
    @State private var district = "Алмалинский"
    @State private var notify = true

    /// Имя обязательно: без него запись в списке не узнать.
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Кто это") {
                    TextField("Имя, например «Даниал»", text: $name)
                        .accessibilityLabel("Имя")
                        .accessibilityIdentifier("name-field")
                }
                Section {
                    Picker("Чувствительность", selection: $sensitivity) {
                        ForEach(Sensitivity.allCases) { s in
                            Label(s.rawValue, systemImage: s.symbol).tag(s)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Для кого проверяем")
                } footer: {
                    Text("Для детей, давления и астмы совет строже: порог AQI \(sensitivity.threshold).")
                }
                Section {
                    Picker("Район", selection: $district) {
                        ForEach(Districts.all, id: \.self) { Text("\($0) район").tag($0) }
                    }
                    .accessibilityIdentifier("district-picker")
                    Toggle("Предупреждать, когда опасно", isOn: $notify)
                }
            }
            .navigationTitle("Новый человек")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        onSave(Person(name: trimmedName, sensitivity: sensitivity, district: district, notify: notify))
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                    .accessibilityIdentifier("save-person")
                }
            }
        }
    }
}

#Preview {
    AddPersonView { _ in }
}
