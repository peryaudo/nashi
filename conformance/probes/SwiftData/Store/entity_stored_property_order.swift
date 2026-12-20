// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class OrderedRow {
    var zebra: Int = 1
    var apple: String = "a"
    var middle: Bool = false
    var banana: Int = 2
    init() {}
}

@MainActor
func probe_SwiftData_Store_entity_stored_property_order(_ r: Recorder) {
    let schema = Schema([OrderedRow.self])
    r.record("stored", schema.entity(for: OrderedRow.self)?.storedProperties.map { $0.name })
}
