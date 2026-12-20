// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}

private func conforms(_ type: Any.Type) -> Bool {
    type is any RelationshipCollection.Type
}

@MainActor
func probe_SwiftData_Store_compile_relationship_set_model(_ r: Recorder) {
    r.record("set", conforms(Set<Row>.self))
    r.record("array", conforms([Row].self))
}
