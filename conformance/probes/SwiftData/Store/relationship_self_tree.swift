// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Node {
    var code: Int
    @Relationship(inverse: \Node.parent) var children: [Node] = []
    var parent: Node?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_self_tree(_ r: Recorder) {
    do {
        let schema = Schema([Node.self])
        let config = ModelConfiguration("relationship_self_tree", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let entity = schema.entity(for: Node.self)
        r.record("parentInverse", entity?.relationshipsByName["parent"]?.inverseName)
        r.record("childrenInverse", entity?.relationshipsByName["children"]?.inverseName)
        let root = Node(1)
        let left = Node(2)
        let right = Node(3)
        let leaf = Node(4)
        let nodes = [root, left, right, leaf]
        root.children.append(left)
        right.parent = root
        left.children.append(leaf)
        func observe(_ phase: String, _ rows: [Node]) {
            r.record(phase + ".codes", rows.map { $0.code })
            r.record(phase + ".parents", rows.map { $0.parent?.code })
            r.record(phase + ".children", rows.map { $0.children.map { $0.code }.sorted() })
        }
        let descriptor = FetchDescriptor<Node>(sortBy: [SortDescriptor(\Node.code)])
        observe("initial", nodes)
        context.insert(root)
        observe("inserted", nodes)
        try context.save()
        observe("saved", nodes)
        let reader = ModelContext(container)
        observe("stored", try reader.fetch(descriptor))
        leaf.parent = right
        observe("moved", nodes)
        try context.save()
        observe("moveSaved", nodes)
        let movedReader = ModelContext(container)
        observe("moveStored", try movedReader.fetch(descriptor))
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
