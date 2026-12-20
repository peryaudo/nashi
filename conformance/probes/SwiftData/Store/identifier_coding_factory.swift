// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

private func shape(_ value: Any) -> Any {
    if let object = value as? [String: Any] { return object.mapValues { shape($0) } }
    if let array = value as? [Any] { return array.map { shape($0) } }
    if value is String { return "string" }
    if value is NSNull { return "null" }
    return "scalar"
}

@MainActor
func probe_SwiftData_Store_identifier_coding_factory(_ r: Recorder) {
    do {
        let original = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 12)
        let data = try JSONEncoder().encode(original)
        r.record("shape", shape(try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)))
        let decoded = try JSONDecoder().decode(PersistentIdentifier.self, from: data)
        r.record("identity", [decoded == original, decoded.id == original.id, decoded.storeIdentifier == original.storeIdentifier, decoded.entityName == original.entityName])
        let stringKey = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: "12")
        r.record("stringKeyComparison", [original < stringKey, original == stringKey, stringKey < original])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
