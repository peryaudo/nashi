// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ name: String) { self.name = name }
}

@Model
private final class Child {
    @Attribute(.unique) var code: Int
    var parent: Parent
    init(_ code: Int, parent: Parent) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_unique_sequential_required_parent_membership(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_sequential_required_parent_membership", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let origin = Parent("origin")
        let destination = Parent("destination")
        let original = Child(1, parent: origin)
        first.insert(original)
        first.insert(destination)
        try first.save()
        let identifier = original.persistentModelID
        let descriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)])
        guard let copy = try second.fetch(descriptor).first(where: { $0.name == "destination" }) else {
            r.record("initialMissing", true)
            return
        }
        let remote = Child(2, parent: copy)
        second.insert(remote)
        try second.save()
        r.record("remoteMembers", copy.children.map { $0.code }.sorted())
        func observe(_ phase: String) {
            r.record(phase + ".members", [origin, destination].map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".changed", [origin.hasChanges, destination.hasChanges])
        }
        let incoming = Child(1, parent: destination)
        first.insert(incoming)
        observe("beforeSave")
        do {
            try first.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(descriptor)
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedParents", parents.map { $0.name })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent.name })
        r.record("storedOriginalIdentifier", children.map { $0.persistentModelID == identifier })
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
