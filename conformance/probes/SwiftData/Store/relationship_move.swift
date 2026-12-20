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
func probe_SwiftData_Store_relationship_move(_ r: Recorder) {
    do {
        let schema = Schema([Shelf.self, Volume.self])
        let config = ModelConfiguration("relationship_move", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Shelf("a")
        let b = Shelf("b")
        let child = Volume(1)
        a.volumes.append(child)
        context.insert(a)
        context.insert(b)
        try context.save()
        child.shelf = b
        r.record("moved", [a.volumes.count, b.volumes.count])
        b.volumes.removeAll()
        r.record("removed", child.shelf == nil)
        b.volumes.append(child)
        b.volumes.append(child)
        r.record("duplicated", b.volumes.count)
        try context.save()
        r.record("savedMembers", b.volumes.map { $0.code }.sorted())
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
