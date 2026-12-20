// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Shelf {
    var title: String
    @Relationship(inverse: \Volume.shelf) var volumes: [Volume] = []
    init(_ title: String) { self.title = title }
}

@Model
private final class Volume {
    @Attribute(.unique) var code: Int
    var note: String?
    @Transient var draft: String = ""
    var shelf: Shelf?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_library_volume_checkout(_ r: Recorder) {
    do {
        let schema = Schema([Shelf.self, Volume.self])
        let config = ModelConfiguration("library_volume_checkout", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let shelf = Shelf("shelf")
        let first = Volume(12)
        let second = Volume(25)
        first.shelf = shelf
        shelf.volumes.append(second)
        func state(_ key: String) {
            r.record(key + ".members", shelf.volumes.map { $0.code }.sorted())
            r.record(key + ".inverse", [first.shelf === shelf, second.shelf === shelf])
        }
        state("before")
        context.insert(shelf)
        state("inserted")
        try context.save()
        state("saved")
        r.record("count", try context.fetchCount(FetchDescriptor<Volume>()))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
