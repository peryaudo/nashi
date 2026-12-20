// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}
private func accept<D: BackingData>(_ data: D) where D.Model == Row {}

@MainActor
func probe_SwiftData_Store_compile_model_identity(_ r: Recorder) {
    let check: (Row, PersistentIdentifier, any Decoder, any Encoder) throws -> Void = { row, id, decoder, encoder in
        _ = row.persistentModelID
        _ = row.modelContext
        _ = Row.schemaMetadata
        _ = row.persistentBackingData
        accept(Row.createBackingData())
        _ = Row(backingData: row.persistentBackingData)
        _ = row.hasChanges
        _ = row.isDeleted
        _ = row.getValue(forKey: \Row.value)
        row.setValue(forKey: \Row.value, to: 1)
        _ = row.getTransformableValue(forKey: \Row.value)
        row.setTransformableValue(forKey: \Row.value, to: 1)
        let data = row.persistentBackingData
        _ = data.metadata
        _ = data.persistentModelID
        _ = data.getValue(forKey: \Row.value)
        data.setValue(forKey: \Row.value, to: 1)
        _ = data.getTransformableValue(forKey: \Row.value)
        data.setTransformableValue(forKey: \Row.value, to: 1)
        _ = id == id
        _ = id < id
        _ = try PersistentIdentifier(from: decoder)
        try id.encode(to: encoder)
        _ = id.storeIdentifier
        _ = id.entityName
        _ = id.id
        _ = id.id == id.id
        var hasher = Hasher()
        id.hash(into: &hasher)
        id.id.hash(into: &hasher)
        _ = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 1)
    }
    _ = check
    r.record("compiles", true)
}
