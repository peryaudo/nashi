// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Target {
    var code: Int
    init(_ code: Int) { self.code = code }
}

@Model
private final class Owner {
    var code: Int
    var target: Target?
    init(_ code: Int, target: Target?) {
        self.code = code
        self.target = target
    }
}

@MainActor
func probe_SwiftData_Store_delete_unpaired_optional_target(_ r: Recorder) {
    do {
        let schema = Schema([Owner.self, Target.self])
        let config = ModelConfiguration("delete_unpaired_optional_target", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("inverseName", schema.entity(for: Owner.self)?.relationshipsByName["target"]?.inverseName)
        let target = Target(2)
        let owner = Owner(1, target: target)
        context.insert(owner)
        try context.save()
        let identifier = target.persistentModelID
        func observe(_ phase: String) {
            r.record(phase + ".sameTarget", owner.target === target)
            r.record(phase + ".nilReference", owner.target == nil)
            r.record(phase + ".changes", [context.hasChanges, owner.hasChanges, target.hasChanges])
            r.record(phase + ".deleted", [owner.isDeleted, target.isDeleted])
            r.record(phase + ".attached", [owner.modelContext === context, target.modelContext === context])
        }
        observe("savedInitial")
        context.delete(target)
        observe("deleted")
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        let owners = try reader.fetch(FetchDescriptor<Owner>())
        r.record("storedOwnerCodes", owners.map { $0.code })
        r.record("storedReferenceNil", owners.map { $0.target == nil })
        r.record("storedTargetIdentity", owners.map { $0.target?.persistentModelID == identifier })
        r.record("storedTargetCount", try reader.fetchCount(FetchDescriptor<Target>()))
        let refetched = try context.fetch(FetchDescriptor<Owner>())
        r.record("refetchedNil", refetched.map { $0.target == nil })
        observe("afterRefetch")
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
