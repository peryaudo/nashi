// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@Model
private final class Note {
    var number: Int
    init(_ number: Int) { self.number = number }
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
private func numbers(_ context: ModelContext, pending: Bool = true) throws -> [Int] {
    var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])
    descriptor.includePendingChanges = pending
    return try context.fetch(descriptor).map { $0.number }
}

@MainActor
private func observe(_ r: Recorder, _ phase: String, _ context: ModelContext, _ held: Row?) throws {
    r.record(phase + ".fetch", try numbers(context))
    r.record(phase + ".stored", try numbers(context, pending: false))
    r.record(phase + ".count", try context.fetchCount(FetchDescriptor<Row>()))
    r.record(phase + ".otherType", try context.fetchCount(FetchDescriptor<Note>()))
    r.record(phase + ".deletedModels", context.deletedModelsArray.count)
    r.record(phase + ".hasChanges", context.hasChanges)
    if let held {
        r.record(phase + ".heldListed", context.deletedModelsArray.contains { $0 === held })
        r.record(phase + ".heldDeleted", held.isDeleted)
        r.record(phase + ".heldAttached", held.modelContext === context)
        r.record(phase + ".heldDetached", held.modelContext == nil)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_subclass_flag(_ r: Recorder) {
    for include in [true, false] {
        let key = include ? "including" : "excluding"
        do {
            let (container, context) = try makeContext("batch_delete_subclass_flag_" + key, [Row.self, Note.self])
            for number in [1, 2, 3] { context.insert(Row(number)) }
            context.insert(Note(9))
            try context.save()
            attempt(r, key + ".call") {
                try context.delete(model: Row.self, where: #Predicate<Row> { $0.number >= 2 }, includeSubclasses: include)
            }
            try observe(r, key + ".called", context, nil)
            attempt(r, key + ".save") { try context.save() }
            r.record(key + ".freshFetch", try numbers(ModelContext(container)))
        } catch {
            r.record(key + ".setupOrFetchError", String(describing: type(of: error)))
        }
    }
}
