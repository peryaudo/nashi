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

@MainActor
func probe_SwiftData_Store_unique_duplicate_saved_owner_fetch_reference(_ r: Recorder) {
    do {
        let schema = Schema([Target.self, Owner.self])
        let config = ModelConfiguration("unique_duplicate_saved_owner_fetch_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let original = Target(1, "original")
        context.insert(original)
        try context.save()
        let incoming = Target(1, "replacement")
        context.insert(incoming)
        try context.save()
        let owner = Owner(10, original)
        context.insert(owner)
        try context.save()
        let ownerID = owner.persistentModelID
        let incomingID = incoming.persistentModelID
        owner.target = incoming
        r.record("pending", context.changedModelsArray.contains { $0 === owner })
        let descriptor = FetchDescriptor<Owner>(predicate: #Predicate<Owner> { $0.code == 10 }, sortBy: [SortDescriptor(\Owner.code)])
        do {
            let rows = try context.fetch(descriptor)
            r.record("codes", rows.map { $0.code })
            r.record("heldOwner", rows.map { $0 === owner })
            r.record("identifiers", rows.map { $0.persistentModelID == ownerID })
            r.record("fetchedReference", rows.map { $0.target === incoming })
            r.record("fetchedTargetID", rows.map { $0.target.persistentModelID == incomingID })
        } catch {
            r.record("fetchErrorDomain", (error as NSError).domain)
            r.record("fetchErrorCode", (error as NSError).code)
        }
        r.record("heldReference", owner.target === incoming)
        r.record("heldTargetID", owner.target.persistentModelID == incomingID)
    } catch {
        r.record("setupErrorDomain", (error as NSError).domain)
        r.record("setupErrorCode", (error as NSError).code)
    }
}
