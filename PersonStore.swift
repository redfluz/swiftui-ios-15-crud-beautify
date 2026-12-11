//
//  PersonStore.swift
//  crud
//
//  Local CRUD store backed by SQLite. No server, no PHP, no network.
//

import Foundation
import Observation
import SQLite3

// SQLite copies the bound text, so the Swift string only has to live
// for the duration of the call. This is the standard destructor for that.
private nonisolated(unsafe) let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

@Observable
final class PersonStore {
    private(set) var persons: [Person] = []

    private var db: OpaquePointer?
    private let isInMemory: Bool

    init(inMemory: Bool = false) {
        isInMemory = inMemory
        do {
            try open()
            try createTableIfNeeded()
            try fetchAll()
        } catch {
            assertionFailure("Failed to set up the database: \(error.localizedDescription)")
        }
    }

    deinit {
        sqlite3_close(db)
    }

    // MARK: - Database setup

    private var databaseURL: URL {
        let folder = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: "crud.sqlite")
    }

    private func open() throws {
        let path = isInMemory ? ":memory:" : databaseURL.path
        guard sqlite3_open(path, &db) == SQLITE_OK else {
            throw databaseError()
        }
    }

    private func createTableIfNeeded() throws {
        let statement = try prepare("""
            CREATE TABLE IF NOT EXISTS person (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                age TEXT NOT NULL
            );
            """)
        defer { sqlite3_finalize(statement) }
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw databaseError()
        }
    }

    // MARK: - CRUD

    func fetchAll() throws {
        let statement = try prepare("SELECT id, name, age FROM person ORDER BY name COLLATE NOCASE;")
        defer { sqlite3_finalize(statement) }

        var result: [Person] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            result.append(
                Person(
                    id: sqlite3_column_int64(statement, 0),
                    name: text(statement, 1),
                    age: text(statement, 2)
                )
            )
        }
        persons = result
    }

    func add(name: String, age: String) throws {
        let statement = try prepare("INSERT INTO person (name, age) VALUES (?, ?);")
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_text(statement, 1, name, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 2, age, -1, SQLITE_TRANSIENT)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw databaseError()
        }
        try fetchAll()
    }

    func update(_ person: Person, name: String, age: String) throws {
        let statement = try prepare("UPDATE person SET name = ?, age = ? WHERE id = ?;")
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_text(statement, 1, name, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 2, age, -1, SQLITE_TRANSIENT)
        sqlite3_bind_int64(statement, 3, person.id)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw databaseError()
        }
        try fetchAll()
    }

    func delete(_ person: Person) throws {
        let statement = try prepare("DELETE FROM person WHERE id = ?;")
        defer { sqlite3_finalize(statement) }
        sqlite3_bind_int64(statement, 1, person.id)
        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw databaseError()
        }
        try fetchAll()
    }

    // MARK: - SQLite helpers

    private func prepare(_ sql: String) throws -> OpaquePointer {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw databaseError()
        }
        return statement
    }

    private func text(_ statement: OpaquePointer, _ column: Int32) -> String {
        guard let value = sqlite3_column_text(statement, column) else { return "" }
        return String(cString: value)
    }

    private func databaseError() -> NSError {
        NSError(
            domain: "PersonStore",
            code: Int(sqlite3_errcode(db)),
            userInfo: [NSLocalizedDescriptionKey: String(cString: sqlite3_errmsg(db))]
        )
    }
}

extension PersonStore {
    /// In-memory store with sample rows, for previews only.
    static var preview: PersonStore {
        let store = PersonStore(inMemory: true)
        try? store.add(name: "Aisyah", age: "24")
        try? store.add(name: "Hafiz", age: "31")
        return store
    }
}
