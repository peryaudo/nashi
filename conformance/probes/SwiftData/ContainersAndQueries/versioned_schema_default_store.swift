// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

private enum Catalog: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 1, 0) }
    static var models: [any PersistentModel.Type] { [Item.self, Tally.self] }

    @Model
    final class Item {
        var label: String
        init(_ label: String) { self.label = label }
    }

    @Model
    final class Tally {
        var amount: Int
        init(_ amount: Int) { self.amount = amount }
    }
}

// Moves the files of the default store aside and puts them back afterwards, so no other probe sees what this one writes.
@MainActor
private func withEmptyDefaultStore(_ url: URL, _ body: () throws -> Void) throws {
    let manager = FileManager.default
    let paths = ["", "-wal", "-shm"].map { url.path + $0 }
    for path in paths where manager.fileExists(atPath: path) {
        try manager.moveItem(atPath: path, toPath: path + ".aside")
    }
    defer {
        for path in paths {
            try? manager.removeItem(atPath: path)
            try? manager.moveItem(atPath: path + ".aside", toPath: path)
        }
    }
    try manager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try body()
}

@MainActor
func probe_SwiftData_ContainersAndQueries_versioned_schema_default_store(_ r: Recorder) {
    let schema = Schema(versionedSchema: Catalog.self)
    r.record("version", [schema.version.major, schema.version.minor, schema.version.patch])
    r.record("entities", schema.entities.map { $0.name }.sorted())
    let url = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false).url
    do {
        try withEmptyDefaultStore(url) {
            do {
                let container = try ModelContainer(for: schema)
                let context = ModelContext(container)
                context.autosaveEnabled = false
                context.insert(Catalog.Item("alpha"))
                context.insert(Catalog.Tally(7))
                try context.save()
                let reader = ModelContext(container)
                r.record("labels", try reader.fetch(FetchDescriptor<Catalog.Item>()).map { $0.label })
                r.record("amounts", try reader.fetch(FetchDescriptor<Catalog.Tally>()).map { $0.amount })
                r.record("containerEntities", container.schema.entities.map { $0.name }.sorted())
            }
        }
    } catch {
        r.record("error", true)
    }
}
