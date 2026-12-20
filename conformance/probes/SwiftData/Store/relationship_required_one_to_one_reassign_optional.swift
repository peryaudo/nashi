// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Owner {
    var code: Int
    @Relationship(inverse: \Partner.owner) var partner: Partner?
    init(_ code: Int) { self.code = code }
}

@Model
private final class Partner {
    var code: Int
    var owner: Owner
    init(_ code: Int, owner: Owner) {
        self.code = code
        self.owner = owner
    }
}

@MainActor
func probe_SwiftData_Store_relationship_required_one_to_one_reassign_optional(_ r: Recorder) {
    do {
        let schema = Schema([Owner.self, Partner.self])
        let config = ModelConfiguration("relationship_required_one_to_one_reassign_optional", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Owner(1)
        let second = Owner(2)
        let original = Partner(10, owner: first)
        let incoming = Partner(20, owner: second)
        first.partner = original
        second.partner = incoming
        context.insert(original)
        context.insert(incoming)
        try context.save()
        let firstID = first.persistentModelID
        let secondID = second.persistentModelID
        let originalID = original.persistentModelID
        let incomingID = incoming.persistentModelID
        func observe(_ phase: String) {
            r.record(phase + ".ownerPartners", [first.partner?.code, second.partner?.code])
            r.record(phase + ".partnerOwners", [original.owner.code, incoming.owner.code])
            r.record(phase + ".ownerRelationIdentity", [first, second].map { [$0.partner === original, $0.partner === incoming] })
            r.record(phase + ".partnerRelationIdentity", [original, incoming].map { [$0.owner === first, $0.owner === second] })
            r.record(phase + ".changes", [context.hasChanges, first.hasChanges, second.hasChanges, original.hasChanges, incoming.hasChanges])
            r.record(phase + ".listed", [context.changedModelsArray.contains { $0 === first }, context.changedModelsArray.contains { $0 === second }, context.changedModelsArray.contains { $0 === original }, context.changedModelsArray.contains { $0 === incoming }])
            r.record(phase + ".attached", [first.modelContext === context, second.modelContext === context, original.modelContext === context, incoming.modelContext === context])
        }
        observe("initial")
        first.partner = incoming
        observe("replaced")
        second.partner = original
        observe("reassigned")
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
        let owners = try reader.fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\Owner.code)]))
        let partners = try reader.fetch(FetchDescriptor<Partner>(sortBy: [SortDescriptor(\Partner.code)]))
        r.record("storedOwnerCodes", owners.map { $0.code })
        r.record("storedOwnerIdentity", owners.map { [$0.persistentModelID == firstID, $0.persistentModelID == secondID] })
        r.record("storedOwnerPartners", owners.map { $0.partner?.code })
        r.record("storedOwnerPartnerIdentity", owners.map { [$0.partner?.persistentModelID == originalID, $0.partner?.persistentModelID == incomingID] })
        r.record("storedPartnerCodes", partners.map { $0.code })
        r.record("storedPartnerIdentity", partners.map { [$0.persistentModelID == originalID, $0.persistentModelID == incomingID] })
        r.record("storedPartnerOwners", partners.map { $0.owner.code })
        r.record("storedPartnerOwnerIdentity", partners.map { [$0.owner.persistentModelID == firstID, $0.owner.persistentModelID == secondID] })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
