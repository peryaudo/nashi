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
func probe_SwiftData_Store_relationship_nullify(_ r: Recorder) {
    do {
        let schema = Schema([Shelf.self, Volume.self])
        let config = ModelConfiguration("relationship_nullify", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Shelf("a")
        let child = Volume(1)
        child.shelf = parent
        context.insert(child)
        try context.save()
        r.record("parents", try context.fetchCount(FetchDescriptor<Shelf>()))
        context.delete(parent)
        r.record("before", child.shelf == nil)
        try context.save()
        r.record("after", child.shelf == nil)
        r.record("children", try context.fetchCount(FetchDescriptor<Volume>()))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
