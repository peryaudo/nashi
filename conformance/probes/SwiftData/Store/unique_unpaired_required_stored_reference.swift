// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Target {
    @Attribute(.unique) var code: Int
    var label: String
    init(_ code: Int, _ label: String) { self.code = code; self.label = label }
}

@Model
private final class Owner {
    var target: Target
    init(_ target: Target) { self.target = target }
}

@MainActor
func probe_SwiftData_Store_unique_unpaired_required_stored_reference(_ r: Recorder) {
    do {
        let schema = Schema([Target.self, Owner.self])
        let config = ModelConfiguration("unique_unpaired_required_stored_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        r.record("inverse", schema.entity(for: Owner.self)?.relationshipsByName["target"]?.inverseName)
        let original = Target(1, "original")
        context.insert(original)
        try context.save()
        let identifier = original.persistentModelID
        let incoming = Target(1, "incoming")
        let owner = Owner(incoming)
        context.insert(owner)
        context.insert(incoming)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        r.record("attached", [original.modelContext === context, incoming.modelContext === context, owner.modelContext === context])
        let reader = ModelContext(container)
        let targets = try reader.fetch(FetchDescriptor<Target>(sortBy: [SortDescriptor(\Target.label)]))
        r.record("storedLabels", targets.map { $0.label })
        r.record("storedIdentifiers", targets.map { $0.persistentModelID == identifier })
        let owners = try reader.fetch(FetchDescriptor<Owner>())
        r.record("storedReference", owners.map { $0.target.persistentModelID == identifier })
        r.record("storedReferenceFetched", owners.map { owner in targets.contains { $0 === owner.target } })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
