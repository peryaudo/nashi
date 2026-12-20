// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Target {
    @Attribute(.unique) var code: Int
    var label: String
    @Relationship(inverse: \Owner.target) var owners: [Owner] = []
    init(_ code: Int, _ label: String) {
        self.code = code
        self.label = label
    }
}

@Model
private final class Owner {
    var code: Int
    var target: Target?
    init(_ code: Int, _ target: Target) {
        self.code = code
        self.target = target
    }
}

@MainActor
func probe_SwiftData_Store_unique_saved_duplicate_paired_optional_stored_reference(_ r: Recorder) {
    do {
        let schema = Schema([Target.self, Owner.self])
        let config = ModelConfiguration("unique_saved_duplicate_paired_optional_stored_reference", schema: schema, isStoredInMemoryOnly: true)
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
        r.record("replacementAttached", [original.modelContext === context, incoming.modelContext === context])
        r.record("replacementIdentifiersEqual", originalID == incomingID)
        let owner = Owner(10, incoming)
        context.insert(owner)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        r.record("ownerAttached", owner.modelContext === context)
        let reader = ModelContext(container)
        let targets = try reader.fetch(FetchDescriptor<Target>(sortBy: [SortDescriptor(\Target.label)]))
        let owners = try reader.fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\Owner.code)]))
        r.record("storedLabels", targets.map { $0.label })
        r.record("storedIdentifiers", targets.map { [$0.persistentModelID == originalID, $0.persistentModelID == incomingID] })
        r.record("storedOwnerCodes", owners.map { $0.code })
        r.record("storedReferences", owners.map { [$0.target?.persistentModelID == originalID, $0.target?.persistentModelID == incomingID] })
        r.record("storedReferenceFetched", owners.map { owner in targets.contains { $0 === owner.target } })
        r.record("storedPresent", owners.map { $0.target != nil })
    } catch {
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
