// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Owner {
    var code: Int
    var secondary: Target?
    var primary: Target?
    init(_ code: Int) { self.code = code }
}

@Model
private final class Target {
    var code: Int
    var owner: Owner?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_unpaired_optional_inference(_ r: Recorder) {
    do {
        let schema = Schema([Owner.self, Target.self])
        func schemaState(_ phase: String) {
            for entity in schema.entities.sorted(by: { $0.name < $1.name }) {
                for relationship in entity.relationships.sorted(by: { $0.name < $1.name }) {
                    r.record(phase + "." + entity.name + "." + relationship.name, relationship.inverseName)
                }
            }
        }
        schemaState("schema")
        let config = ModelConfiguration("relationship_unpaired_optional_inference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        schemaState("containerSchema")
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let owner = Owner(1)
        let target = Target(2)
        func observe(_ phase: String) {
            r.record(phase + ".primary", owner.primary?.code)
            r.record(phase + ".secondary", owner.secondary?.code)
            r.record(phase + ".owner", target.owner?.code)
        }
        func clearAll() {
            owner.primary = nil
            owner.secondary = nil
            target.owner = nil
        }
        func exercise(_ phase: String) {
            observe(phase + ".initial")
            owner.primary = target
            observe(phase + ".primaryAssigned")
            owner.primary = nil
            observe(phase + ".primaryCleared")
            clearAll()
            owner.secondary = target
            observe(phase + ".secondaryAssigned")
            owner.secondary = nil
            observe(phase + ".secondaryCleared")
            clearAll()
            target.owner = owner
            observe(phase + ".ownerAssigned")
            target.owner = nil
            observe(phase + ".ownerCleared")
            clearAll()
            owner.primary = target
            owner.secondary = target
            observe(phase + ".bothAssigned")
            target.owner = nil
            observe(phase + ".bothThenOwnerCleared")
            clearAll()
        }
        exercise("detached")
        context.insert(owner)
        context.insert(target)
        try context.save()
        exercise("attached")
        owner.primary = target
        owner.secondary = target
        observe("beforeSave")
        try context.save()
        observe("afterSave")
        let reader = ModelContext(container)
        let owners = try reader.fetch(FetchDescriptor<Owner>())
        let targets = try reader.fetch(FetchDescriptor<Target>())
        r.record("stored.primary", owners.map { $0.primary?.code })
        r.record("stored.secondary", owners.map { $0.secondary?.code })
        r.record("stored.owner", targets.map { $0.owner?.code })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
