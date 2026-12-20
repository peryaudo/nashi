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
func probe_SwiftData_Store_schema_entities(_ r: Recorder) {
    let both = Schema([Shelf.self, Volume.self], version: Schema.Version(2, 1, 0))
    let root = Schema([Shelf.self])
    r.record("both", both.entities.map { $0.name }.sorted())
    r.record("root", root.entities.map { $0.name }.sorted())
    r.record("keys", both.entitiesByName.keys.sorted())
    r.record("versions", [both.version.description, root.version.description])
    r.record("entityName", Schema.entityName(for: Volume.self))
}
