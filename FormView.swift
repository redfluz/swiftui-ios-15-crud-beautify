//
//  FormView.swift
//  crud
//

import SwiftUI

struct FormView: View {
    @Environment(PersonStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let person: Person?

    @State private var name: String
    @State private var age: String
    @State private var errorMessage: String?

    init(person: Person? = nil) {
        self.person = person
        _name = State(initialValue: person?.name ?? "")
        _age = State(initialValue: person?.age ?? "")
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !age.isEmpty
    }

    var body: some View {
        Form {
            Section("Person") {
                TextField("Name", text: $name)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                TextField("Age", text: $age)
                    .keyboardType(.numberPad)
            }
        }
        .navigationTitle(person == nil ? "New Person" : "Edit Person")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save", systemImage: "square.and.pencil") {
                    save()
                }
                .disabled(!isValid)
            }
        }
        .alert("Something went wrong", isPresented: isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func save() {
        do {
            if let person {
                try store.update(person, name: name, age: age)
            } else {
                try store.add(name: name, age: age)
            }
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var isShowingError: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }
}

#Preview {
    NavigationStack {
        FormView()
    }
    .environment(PersonStore.preview)
}
