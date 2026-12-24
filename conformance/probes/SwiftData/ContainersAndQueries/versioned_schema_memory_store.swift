// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

private enum Library: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(3, 0, 4) }
    static var models: [any PersistentModel.Type] { [Book.self, Loan.self] }

    @Model
    final class Book {
        var label: String
        init(_ label: String) { self.label = label }
    }

    @Model
    final class Loan {
        var amount: Int
        init(_ amount: Int) { self.amount = amount }
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_versioned_schema_memory_store(_ r: Recorder) {
    let schema = Schema(versionedSchema: Library.self)
    r.record("version", [schema.version.major, schema.version.minor, schema.version.patch])
    r.record("entities", schema.entities.map { $0.name }.sorted())
    do {
        let configuration = ModelConfiguration("versioned_schema_memory_store", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        do {
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Library.Book("alpha"))
            context.insert(Library.Loan(7))
            try context.save()
            let reader = ModelContext(container)
            r.record("labels", try reader.fetch(FetchDescriptor<Library.Book>()).map { $0.label })
            r.record("amounts", try reader.fetch(FetchDescriptor<Library.Loan>()).map { $0.amount })
            r.record("containerEntities", container.schema.entities.map { $0.name }.sorted())
        }
    } catch {
        r.record("error", true)
    }
}
