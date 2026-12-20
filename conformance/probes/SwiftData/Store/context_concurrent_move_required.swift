// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var code: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent
    init(_ code: Int, parent: Parent) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_context_concurrent_move_required(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_concurrent_move_required", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let source = Parent(1)
        let destination = Parent(2)
        let third = Parent(3)
        let child = Child(10, parent: source)
        first.insert(child)
        first.insert(destination)
        first.insert(third)
        try first.save()
        let identifier = child.persistentModelID
        let parents = [source, destination, third]
        let parentDescriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)])
        let childDescriptor = FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)])
        let heldParents = try second.fetch(parentDescriptor)
        guard heldParents.count == 3,
              let heldThird = heldParents.first(where: { $0.code == 3 }),
              let heldChild = try second.fetch(childDescriptor).first else {
            r.record("initialMissing", true)
            return
        }
        func observe(_ phase: String) {
            r.record(phase + ".firstMembership", parents.map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".secondMembership", heldParents.map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".childParents", [child.parent.code, heldChild.parent.code])
            r.record(phase + ".firstReferenceIdentity", parents.map { child.parent === $0 })
            r.record(phase + ".secondReferenceIdentity", heldParents.map { heldChild.parent === $0 })
            r.record(phase + ".contextChanges", [first.hasChanges, second.hasChanges])
            r.record(phase + ".parentChanges", [parents.map { $0.hasChanges }, heldParents.map { $0.hasChanges }])
            r.record(phase + ".childChanges", [child.hasChanges, heldChild.hasChanges])
            r.record(phase + ".firstListed", parents.map { parent in first.changedModelsArray.contains { $0 === parent } })
            r.record(phase + ".secondListed", heldParents.map { parent in second.changedModelsArray.contains { $0 === parent } })
            r.record(phase + ".childListed", [first.changedModelsArray.contains { $0 === child }, second.changedModelsArray.contains { $0 === heldChild }])
        }
        observe("initial")
        child.parent = destination
        observe("firstMoved")
        try first.save()
        observe("firstSaved")
        heldChild.parent = heldThird
        observe("secondMoved")
        do {
            try second.save()
            r.record("secondSaved", true)
        } catch {
            let nsError = error as NSError
            r.record("secondErrorType", String(describing: type(of: error)))
            r.record("secondErrorDomain", nsError.domain)
            r.record("secondErrorCode", nsError.code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        observe("afterSecondSave")
        let reader = ModelContext(container)
        let storedParents = try reader.fetch(parentDescriptor)
        r.record("storedParentCodes", storedParents.map { $0.code })
        r.record("storedMembership", storedParents.map { $0.children.map { $0.code }.sorted() })
        let storedChildren = try reader.fetch(childDescriptor)
        r.record("storedChildCodes", storedChildren.map { $0.code })
        r.record("storedChildParents", storedChildren.map { $0.parent.code })
        r.record("storedChildIdentity", storedChildren.map { $0.persistentModelID == identifier })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
