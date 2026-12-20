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
    var target: Target
    init(_ code: Int, target: Target) {
        self.code = code
        self.target = target
    }
}

@MainActor
func probe_SwiftData_Store_delete_unpaired_required_target_save(_ r: Recorder) {
    do {
        let schema = Schema([Owner.self, Target.self])
        let config = ModelConfiguration("delete_unpaired_required_target_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("inverseName", schema.entity(for: Owner.self)?.relationshipsByName["target"]?.inverseName)
        let target = Target(2)
        let owner = Owner(1, target: target)
        context.insert(owner)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".changes", [context.hasChanges, owner.hasChanges, target.hasChanges])
            r.record(phase + ".deleted", [owner.isDeleted, target.isDeleted])
            r.record(phase + ".attached", [owner.modelContext === context, target.modelContext === context])
        }
        observe("initial")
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
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        r.record("storedOwnerCount", try reader.fetchCount(FetchDescriptor<Owner>()))
        r.record("storedTargetCount", try reader.fetchCount(FetchDescriptor<Target>()))
    } catch {
        let nsError = error as NSError
        r.record("setupOrCountErrorType", String(describing: type(of: error)))
        r.record("setupOrCountErrorDomain", nsError.domain)
        r.record("setupOrCountErrorCode", nsError.code)
    }
}
