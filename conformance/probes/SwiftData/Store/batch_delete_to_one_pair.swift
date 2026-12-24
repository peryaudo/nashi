// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Person {
    var code: Int
    @Relationship(inverse: \Badge.owner) var badge: Badge?
    init(_ code: Int) { self.code = code }
}

@Model
private final class Badge {
    var code: Int
    var owner: Person?
    init(_ code: Int) { self.code = code }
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
func probe_SwiftData_Store_batch_delete_to_one_pair(_ r: Recorder) {
    for batch in [true, false] {
        let key = batch ? "batch" : "single"
        do {
            let (container, context) = try makeContext("batch_delete_to_one_pair_" + key, [Person.self, Badge.self])
            let people = [Person(1), Person(2)]
            let badges = [Badge(1), Badge(2)]
            for index in 0..<2 {
                context.insert(people[index])
                context.insert(badges[index])
                people[index].badge = badges[index]
            }
            try context.save()
            attempt(r, key + ".call") {
                let predicate = #Predicate<Badge> { $0.code == 1 }
                if batch {
                    try context.delete(model: Badge.self, where: predicate)
                } else {
                    for match in try context.fetch(FetchDescriptor(predicate: predicate)) { context.delete(match) }
                }
            }
            r.record(key + ".called.hasChanges", context.hasChanges)
            r.record(key + ".called.badgesDeleted", badges.map { $0.isDeleted })
            attempt(r, key + ".save") { try context.save() }
            let reader = ModelContext(container)
            let storedPeople = try reader.fetch(FetchDescriptor<Person>(sortBy: [SortDescriptor(\Person.code)]))
            let identifiers = badges.map { $0.persistentModelID }
            r.record(key + ".stored.people", storedPeople.map { $0.code })
            r.record(key + ".stored.badgeLinks", storedPeople.map { person -> Int in
                guard let badge = person.badge else { return 0 }
                return (identifiers.firstIndex(of: badge.persistentModelID) ?? -2) + 1
            })
            r.record(key + ".stored.badges", try reader.fetch(FetchDescriptor<Badge>(sortBy: [SortDescriptor(\Badge.code)])).map { $0.code })
        } catch {
            r.record(key + ".setupOrFetchError", String(describing: type(of: error)))
        }
    }
}
