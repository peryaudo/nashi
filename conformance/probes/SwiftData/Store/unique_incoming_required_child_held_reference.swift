// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    @Attribute(.unique) var code: Int
    var label: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int, _ label: String) {
        self.code = code
        self.label = label
    }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent
    init(_ code: Int, _ parent: Parent) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_unique_incoming_required_child_held_reference(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_incoming_required_child_held_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let original = Parent(1, "original")
        context.insert(original)
        try context.save()
        let originalID = original.persistentModelID
        let incoming = Parent(1, "incoming")
        let child = Child(10, incoming)
        context.insert(incoming)
        context.insert(child)
        let incomingID = incoming.persistentModelID
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        r.record("attached", [original.modelContext === context, incoming.modelContext === context, child.modelContext === context])
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.label)]))
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedLabels", parents.map { $0.label })
        r.record("storedIdentifiers", parents.map { [$0.persistentModelID == originalID, $0.persistentModelID == incomingID, $0.persistentModelID == incoming.persistentModelID] })
        r.record("storedChildCodes", children.map { $0.code })
        r.record("heldParent", [child.parent === original, child.parent === incoming])
        r.record("heldIdentifier", [child.parent.persistentModelID == originalID, child.parent.persistentModelID == incomingID])
        r.record("heldMembership", [original, incoming].map { parent in parent.children.contains { $0 === child } })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
