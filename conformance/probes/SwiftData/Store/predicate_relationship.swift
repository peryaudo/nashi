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
func probe_SwiftData_Store_predicate_relationship(_ r: Recorder) {
    do {
        let schema = Schema([Shelf.self, Volume.self])
        let config = ModelConfiguration("predicate_relationship", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let empty = Shelf("empty")
        let full = Shelf("full")
        full.volumes.append(Volume(1))
        full.volumes.append(Volume(2))
        context.insert(empty)
        context.insert(full)
        try context.save()
        let predicates = [
            #Predicate<Shelf> { $0.volumes.isEmpty },
            #Predicate<Shelf> { $0.volumes.contains { $0.code == 2 } }
        ]
        for (index, predicate) in predicates.enumerated() {
            let key = String(index)
            r.record(key + ".evaluated", try [empty, full].filter { try predicate.evaluate($0) }.map { $0.title })
            do {
                let descriptor = FetchDescriptor<Shelf>(predicate: predicate, sortBy: [SortDescriptor(\Shelf.title)])
                r.record(key + ".store", try context.fetch(descriptor).map { $0.title })
            } catch {
                r.record(key + ".error", String(describing: type(of: error)))
            }
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
