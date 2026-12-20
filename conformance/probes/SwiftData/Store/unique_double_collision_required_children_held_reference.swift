// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    @Attribute(.unique) var code: Int
    @Attribute(.unique) var label: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int, _ label: String) { self.code = code; self.label = label }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent
    init(_ code: Int, _ parent: Parent) { self.code = code; self.parent = parent }
}

@MainActor
func probe_SwiftData_Store_unique_double_collision_required_children_held_reference(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_double_collision_required_children_held_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let first = Parent(1, "first")
        let second = Parent(2, "second")
        let child = Child(10, second)
        let otherChild = Child(20, first)
        context.insert(first)
        context.insert(child)
        context.insert(otherChild)
        try context.save()
        let identifiers = [first.persistentModelID, second.persistentModelID]
        let incoming = Parent(1, "second")
        context.insert(incoming)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        r.record("attached", [first.modelContext === context, second.modelContext === context, child.modelContext === context])
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.label)]))
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedLabels", parents.map { $0.label })
        r.record("storedIdentifiers", parents.map { identifiers.firstIndex(of: $0.persistentModelID) })
        r.record("storedChildCodes", children.map { $0.code })
        r.record("heldMembership", [first, second].map { parent in parent.children.contains { $0 === child } })
        r.record("heldParentIdentity", [child.parent === first, child.parent === second])
        r.record("heldParentIdentifier", identifiers.firstIndex(of: child.parent.persistentModelID))
        r.record("otherHeldMembership", [first, second].map { parent in parent.children.contains { $0 === otherChild } })
        r.record("otherHeldParentIdentity", [otherChild.parent === first, otherChild.parent === second])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
