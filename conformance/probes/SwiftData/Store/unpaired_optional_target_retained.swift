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
func probe_SwiftData_Store_unpaired_optional_target_retained(_ r: Recorder) {
    do {
        let schema = Schema([Owner.self, Target.self])
        let config = ModelConfiguration("unpaired_optional_target_retained", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let target = Target(2)
        let owner = Owner(1, target: target)
        context.insert(owner)
        try context.save()
        let reader = ModelContext(container)
        let owners = try reader.fetch(FetchDescriptor<Owner>())
        r.record("storedOwnerCodes", owners.map { $0.code })
        r.record("storedTargetCodes", owners.map { $0.target?.code })
        r.record("storedTargetIdentity", owners.map { $0.target?.persistentModelID == target.persistentModelID })
        r.record("storedTargetCount", try reader.fetchCount(FetchDescriptor<Target>()))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
