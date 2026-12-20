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

@Model
private final class Observer {
    var code: Int
    var target: Parent?
    init(_ code: Int, _ target: Parent) {
        self.code = code
        self.target = target
    }
}

@MainActor
func probe_SwiftData_Store_unique_collision_mixed_references_unpaired_reference(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self, Observer.self])
        let config = ModelConfiguration("unique_collision_mixed_references_unpaired_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("observerInverse", schema.entity(for: Observer.self)?.relationshipsByName["target"]?.inverseName)
        let first = Parent(1, "first")
        let second = Parent(2, "second")
        context.insert(Child(10, first))
        context.insert(Child(20, second))
        context.insert(Observer(100, first))
        context.insert(Observer(200, second))
        try context.save()
        let identifiers = [first.persistentModelID, second.persistentModelID]
        second.code = 1
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.label)]))
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        let observers = try reader.fetch(FetchDescriptor<Observer>(sortBy: [SortDescriptor(\Observer.code)]))
        r.record("storedCodes", parents.map { $0.code })
        r.record("storedLabels", parents.map { $0.label })
        r.record("storedIdentifiers", parents.map { identifiers.firstIndex(of: $0.persistentModelID) })
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedObserverCodes", observers.map { $0.code })
        r.record("storedObserverTargets", observers.map { observer in observer.target.flatMap { identifiers.firstIndex(of: $0.persistentModelID) } })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
