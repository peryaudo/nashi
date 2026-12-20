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
func probe_SwiftData_Store_unique_duplicate_pending_required_after_rollback_save(_ r: Recorder) {
    do {
        let schema = Schema([Target.self, Owner.self])
        let config = ModelConfiguration("unique_duplicate_pending_required_after_rollback_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("inverse", schema.entity(for: Owner.self)?.relationshipsByName["target"]?.inverseName)
        let original = Target(1, "original")
        context.insert(original)
        try context.save()
        let originalID = original.persistentModelID
        let incoming = Target(1, "replacement")
        context.insert(incoming)
        try context.save()
        let incomingID = incoming.persistentModelID
        r.record("replacementIdentifiersEqual", originalID == incomingID)
        let owner = Owner(10, incoming)
        context.insert(owner)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
        }
        r.record("pending", context.insertedModelsArray.contains { $0 === owner })
        let ownerID = owner.persistentModelID
        context.rollback()
        let descriptor = FetchDescriptor<Owner>(sortBy: [SortDescriptor(\Owner.code)])
        let owners = try context.fetch(descriptor)
        r.record("codes", owners.map { $0.code })
        r.record("heldOwner", owners.map { $0 === owner })
        r.record("ownerDetached", owner.modelContext == nil)
        r.record("fetchedIdentifiers", owners.map { $0.persistentModelID == ownerID })
        r.record("fetchedAttached", owners.map { $0.modelContext === context })
        r.record("fetchedPending", owners.map { fetched in context.insertedModelsArray.contains { $0 === fetched } })
        r.record("contextChanged", context.hasChanges)
        do {
            try context.save()
            r.record("laterSaved", true)
        } catch {
            r.record("laterSaveErrorDomain", (error as NSError).domain)
            r.record("laterSaveErrorCode", (error as NSError).code)
        }
        let again = try context.fetch(descriptor)
        r.record("refetchedCodes", again.map { $0.code })
        r.record("refetchedIdentity", again.map { fetched in owners.contains { $0 === fetched } })
        r.record("sameFetchedIdentifier", again.map { fetched in owners.contains { $0.persistentModelID == fetched.persistentModelID } })
        let reader = ModelContext(container)
        let stored = try reader.fetch(descriptor)
        r.record("freshCodes", stored.map { $0.code })
        r.record("freshIdentifiers", stored.map { $0.persistentModelID == ownerID })
    } catch {
        r.record("setupErrorType", String(describing: type(of: error)))
        r.record("setupErrorDomain", (error as NSError).domain)
        r.record("setupErrorCode", (error as NSError).code)
    }
}
