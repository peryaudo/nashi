// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Target {
    @Attribute(.unique) var code: Int
    var label: String
    init(_ code: Int, _ label: String) {
        self.code = code
        self.label = label
    }
}

@Model
private final class Owner {
    var code: Int
    var target: Target
    init(_ code: Int, _ target: Target) {
        self.code = code
        self.target = target
    }
}

@Model
private final class Group {
    var code: Int
    var owner: Owner
    init(_ code: Int, _ owner: Owner) {
        self.code = code
        self.owner = owner
    }
}

@MainActor
func probe_SwiftData_Store_unique_duplicate_pending_owner_traversal_reference(_ r: Recorder) {
    do {
        let schema = Schema([Target.self, Owner.self, Group.self])
        let config = ModelConfiguration("unique_duplicate_pending_owner_traversal_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let original = Target(1, "original")
        context.insert(original)
        try context.save()
        let incoming = Target(1, "replacement")
        context.insert(incoming)
        try context.save()
        let incomingID = incoming.persistentModelID
        let owner = Owner(10, incoming)
        context.insert(owner)
        let group = Group(20, owner)
        context.insert(group)
        r.record("pending", context.insertedModelsArray.contains { $0 === owner })
        let descriptor = FetchDescriptor<Group>(predicate: #Predicate<Group> { $0.owner.target.code == 1 }, sortBy: [SortDescriptor(\Group.code)])
        do {
            let rows = try context.fetch(descriptor)
            r.record("codes", rows.map { $0.code })
            r.record("heldGroup", rows.map { $0 === group })
            r.record("fetchedOwner", rows.map { $0.owner === owner })
            r.record("fetchedReference", rows.map { $0.owner.target === incoming })
            r.record("fetchedTargetID", rows.map { $0.owner.target.persistentModelID == incomingID })
        } catch {
            r.record("fetchErrorDomain", (error as NSError).domain)
            r.record("fetchErrorCode", (error as NSError).code)
        }
        r.record("heldOwner", group.owner === owner)
        r.record("heldReference", owner.target === incoming)
        r.record("heldTargetID", owner.target.persistentModelID == incomingID)
    } catch {
        r.record("setupErrorDomain", (error as NSError).domain)
        r.record("setupErrorCode", (error as NSError).code)
    }
}
