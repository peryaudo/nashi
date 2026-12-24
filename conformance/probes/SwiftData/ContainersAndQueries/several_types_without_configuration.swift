// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Row {
    var rank: Int = 0
    init() {}
}

@Model
private final class Extra {
    var number: Int = 0
    init() {}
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
func probe_SwiftData_ContainersAndQueries_several_types_without_configuration(_ r: Recorder) {
    let url = ModelConfiguration(schema: Schema([Row.self, Extra.self]), isStoredInMemoryOnly: false).url
    do {
        try withEmptyDefaultStore(url) {
            do {
                let container = try ModelContainer(for: Row.self, Extra.self)
                r.record("entities", container.schema.entities.map { $0.name }.sorted())
                r.record("configurationCount", container.configurations.count)
                let context = ModelContext(container)
                context.autosaveEnabled = false
                let first = Row()
                first.rank = 4
                let second = Extra()
                second.number = 9
                context.insert(first)
                context.insert(second)
                try context.save()
                let reader = ModelContext(container)
                r.record("firstValues", try reader.fetch(FetchDescriptor<Row>()).map { $0.rank })
                r.record("secondValues", try reader.fetch(FetchDescriptor<Extra>()).map { $0.number })
            }
        }
    } catch {
        r.record("error", true)
    }
}
