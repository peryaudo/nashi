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
private func makeContext(_ name: String, _ types: [any PersistentModel.Type]) throws -> (ModelContainer, ModelContext) {
    let schema = Schema(types)
    let config = ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [config])
    let context = ModelContext(container)
    context.autosaveEnabled = false
    return (container, context)
}

@MainActor
private func attempt(_ r: Recorder, _ key: String, _ body: () throws -> Void) {
    do {
        try body()
        r.record(key + ".threw", false)
    } catch {
        let nsError = error as NSError
        r.record(key + ".threw", true)
        r.record(key + ".errorType", String(describing: type(of: error)))
        r.record(key + ".errorDomain", nsError.domain)
        r.record(key + ".errorCode", nsError.code)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_unpaired_reference(_ r: Recorder) {
    do {
        let (container, context) = try makeContext("batch_delete_unpaired_reference", [Owner.self, Target.self])
        let target = Target(2)
        let owner = Owner(1, target: target)
        context.insert(owner)
        try context.save()
        let identifier = target.persistentModelID
        attempt(r, "call") { try context.delete(model: Target.self) }
        r.record("called.changes", [context.hasChanges, owner.hasChanges, target.hasChanges])
        r.record("called.deleted", [owner.isDeleted, target.isDeleted])
        r.record("called.nilReference", owner.target == nil)
        attempt(r, "save") { try context.save() }
        let reader = ModelContext(container)
        let owners = try reader.fetch(FetchDescriptor<Owner>())
        r.record("storedOwnerCodes", owners.map { $0.code })
        r.record("storedReferenceNil", owners.map { $0.target == nil })
        r.record("storedTargetIdentity", owners.map { $0.target?.persistentModelID == identifier })
        r.record("storedTargetCount", try reader.fetchCount(FetchDescriptor<Target>()))
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
