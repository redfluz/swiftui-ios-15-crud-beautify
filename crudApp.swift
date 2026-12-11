//
//  crudApp.swift
//  crud
//

import SwiftUI

@main
struct crudApp: App {
    @State private var store = PersonStore()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ListView()
            }
            .environment(store)
        }
    }
}
