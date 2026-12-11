//
//  ListView.swift
//  crud
//

import SwiftUI

enum Route: Hashable {
    case newPerson
    case editPerson(Person)
}

struct ListView: View {
    @Environment(PersonStore.self) private var store

    @State private var searchText = ""
    @State private var errorMessage: String?

    private var filteredPersons: [Person] {
        guard !searchText.isEmpty else { return store.persons }
        return store.persons.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.age.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            ForEach(filteredPersons) { person in
                NavigationLink(value: Route.editPerson(person)) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(person.name, systemImage: "person.circle")
                            .font(.headline)
                        Label(person.age, systemImage: "number")
                            .font(.subheadline)
                    }
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    do {
                        try store.delete(filteredPersons[index])
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
        .navigationTitle("List")
        .searchable(text: $searchText, prompt: "Search name or age")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(value: Route.newPerson) {
                    Image(systemName: "plus")
                }
            }
        }
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .newPerson:
                FormView()
            case .editPerson(let person):
                FormView(person: person)
            }
        }
        .alert("Something went wrong", isPresented: isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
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
        ListView()
    }
    .environment(PersonStore.preview)
}
