// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var code: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    var featured: Child?
    init(_ code: Int) { self.code = code }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_explicit_and_secondary(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("relationship_explicit_and_secondary", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for entity in schema.entities.sorted(by: { $0.name < $1.name }) {
            for relationship in entity.relationships.sorted(by: { $0.name < $1.name }) {
                r.record(entity.name + "." + relationship.name + ".inverse", relationship.inverseName)
            }
        }
        let first = Parent(1)
        let second = Parent(2)
        let child = Child(10)
        let other = Child(20)
        first.children.append(other)
        second.children.append(child)
        func observe(_ phase: String) {
            r.record(phase + ".parents", [child.parent?.code, other.parent?.code])
            r.record(phase + ".members", [first.children.map { $0.code }.sorted(), second.children.map { $0.code }.sorted()])
            r.record(phase + ".featured", [first.featured?.code, second.featured?.code])
        }
        observe("initial")
        first.featured = child
        observe("assigned")
        context.insert(first)
        context.insert(second)
        observe("inserted")
        try context.save()
        observe("assignedSaved")
        let assignedReader = ModelContext(container)
        let parentDescriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)])
        let childDescriptor = FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)])
        func stored(_ reader: ModelContext, _ phase: String) throws {
            let parents = try reader.fetch(parentDescriptor)
            let children = try reader.fetch(childDescriptor)
            r.record(phase + ".members", parents.map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".featured", parents.map { $0.featured?.code })
            r.record(phase + ".parents", children.map { $0.parent?.code })
        }
        try stored(assignedReader, "assignedStored")
        first.featured = nil
        observe("cleared")
        try context.save()
        observe("clearedSaved")
        try stored(ModelContext(container), "clearedStored")
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
