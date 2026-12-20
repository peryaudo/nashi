// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_insert_lifecycle(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("insert_lifecycle", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let row = Row(1, "one")
        let original = row.persistentModelID
        var all = FetchDescriptor<Row>()
        all.includePendingChanges = false
        func state(_ key: String) throws {
            r.record(key + ".flags", [context.hasChanges, row.modelContext === context, row.hasChanges, row.isDeleted])
            r.record(key + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
            r.record(key + ".counts", [try context.fetchCount(FetchDescriptor<Row>()), try context.fetchCount(all)])
            r.record(key + ".id", [row.persistentModelID == original, row.persistentModelID.storeIdentifier == nil])
        }
        try state("initial")
        context.insert(row)
        context.insert(row)
        try state("inserted")
        try context.save()
        try state("saved")
        r.record("entity", row.persistentModelID.entityName)
        let registered: Row? = context.registeredModel(for: original)
        r.record("oldRegistration", registered === row)
        row.label = "two"
        try state("changed")
        row.label = "two"
        try state("repeated")
        try context.save()
        try state("resaved")
        context.delete(row)
        try state("deleted")
        try context.save()
        try state("removed")
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
