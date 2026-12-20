// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Group {
    var code: Int
    @Relationship(inverse: \Member.groups) var members: [Member] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Member {
    var code: Int
    var groups: [Group] = []
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_many_to_many_delete(_ r: Recorder) {
    do {
        let schema = Schema([Group.self, Member.self])
        let config = ModelConfiguration("relationship_many_to_many_delete", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("groupInverse", schema.entity(for: Group.self)?.relationshipsByName["members"]?.inverseName)
        r.record("memberInverse", schema.entity(for: Member.self)?.relationshipsByName["groups"]?.inverseName)
        let a = Group(1)
        let b = Group(2)
        let c = Group(3)
        let x = Member(10)
        let y = Member(20)
        let z = Member(30)
        let groups = [a, b, c]
        let members = [x, y, z]
        a.members.append(contentsOf: [x, y])
        b.members.append(contentsOf: [y, z])
        x.groups.append(c)
        z.groups.append(c)
        func observe(_ phase: String, _ groups: [Group], _ members: [Member]) {
            r.record(phase + ".groupCodes", groups.map { $0.code })
            r.record(phase + ".memberCodes", members.map { $0.code })
            r.record(phase + ".groupMembers", groups.map { $0.members.map { $0.code }.sorted() })
            r.record(phase + ".memberGroups", members.map { $0.groups.map { $0.code }.sorted() })
        }
        func stored(_ phase: String) throws {
            let reader = ModelContext(container)
            let storedGroups = try reader.fetch(FetchDescriptor<Group>(sortBy: [SortDescriptor(\Group.code)]))
            let storedMembers = try reader.fetch(FetchDescriptor<Member>(sortBy: [SortDescriptor(\Member.code)]))
            observe(phase, storedGroups, storedMembers)
        }
        observe("initial", groups, members)
        for group in groups where group.modelContext == nil { context.insert(group) }
        for member in members where member.modelContext == nil { context.insert(member) }
        observe("inserted", groups, members)
        try context.save()
        observe("saved", groups, members)
        try stored("stored")
        a.members.removeAll { $0 === y }
        observe("removed", groups, members)
        try context.save()
        observe("removalSaved", groups, members)
        try stored("removalStored")
        context.delete(z)
        observe("deleted", groups, members)
        r.record("pendingDeletion", [z.isDeleted, context.hasChanges])
        try context.save()
        observe("deletionSaved", groups, [x, y])
        r.record("detached", z.modelContext == nil)
        try stored("deletionStored")
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
