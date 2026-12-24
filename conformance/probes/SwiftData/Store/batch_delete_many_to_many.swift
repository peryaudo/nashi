// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Tag {
    var code: Int
    @Relationship(inverse: \Item.tags) var items: [Item] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Item {
    var code: Int
    var tags: [Tag] = []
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
func probe_SwiftData_Store_batch_delete_many_to_many(_ r: Recorder) {
    for batch in [true, false] {
        let key = batch ? "batch" : "single"
        do {
            let (container, context) = try makeContext("batch_delete_many_to_many_" + key, [Tag.self, Item.self])
            let tags = [Tag(1), Tag(2)]
            let items = [Item(1), Item(2)]
            for tag in tags { context.insert(tag) }
            for item in items { context.insert(item) }
            items[0].tags = [tags[0], tags[1]]
            items[1].tags = [tags[1]]
            try context.save()
            attempt(r, key + ".call") {
                let predicate = #Predicate<Tag> { $0.code == 1 }
                if batch {
                    try context.delete(model: Tag.self, where: predicate)
                } else {
                    for match in try context.fetch(FetchDescriptor(predicate: predicate)) { context.delete(match) }
                }
            }
            r.record(key + ".called.hasChanges", context.hasChanges)
            attempt(r, key + ".save") { try context.save() }
            let reader = ModelContext(container)
            let storedTags = try reader.fetch(FetchDescriptor<Tag>(sortBy: [SortDescriptor(\Tag.code)]))
            let storedItems = try reader.fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.code)]))
            let tagIdentifiers = tags.map { $0.persistentModelID }
            let itemIdentifiers = items.map { $0.persistentModelID }
            r.record(key + ".stored.tags", storedTags.map { $0.code })
            r.record(key + ".stored.items", storedItems.map { $0.code })
            r.record(key + ".stored.tagMembers", storedTags.map { tag -> [Int] in
                tag.items.map { item -> Int in (itemIdentifiers.firstIndex(of: item.persistentModelID) ?? -1) + 1 }.sorted()
            })
            r.record(key + ".stored.itemMembers", storedItems.map { item -> [Int] in
                item.tags.map { tag -> Int in (tagIdentifiers.firstIndex(of: tag.persistentModelID) ?? -1) + 1 }.sorted()
            })
        } catch {
            r.record(key + ".setupOrFetchError", String(describing: type(of: error)))
        }
    }
}
