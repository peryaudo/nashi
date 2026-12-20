// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_Store_identifier_order(_ r: Recorder) {
    do {
        let first = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 2)
        let second = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 10)
        let duplicate = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 2)
        let otherEntity = try PersistentIdentifier.identifier(for: "store", entityName: "Other", primaryKey: 2)
        let otherStore = try PersistentIdentifier.identifier(for: "another", entityName: "Row", primaryKey: 2)
        func relation(_ key: String, _ lhs: PersistentIdentifier, _ rhs: PersistentIdentifier) {
            r.record(key, [lhs < rhs, lhs == rhs, rhs < lhs])
        }
        relation("numericKeys", first, second)
        relation("equalKeys", first, duplicate)
        relation("entityNames", first, otherEntity)
        relation("storeNames", first, otherStore)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
