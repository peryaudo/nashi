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

private func check<C: RelationshipCollection>(_ collection: C) where C.PersistentElement == Row {
    let _: Row.Type = C.PersistentElement.self
}

@MainActor
func probe_SwiftData_Store_compile_relationship_optional_model(_ r: Recorder) {
    r.record("optionalModel", conforms(Row?.self))
    r.record("optionalArray", conforms([Row]?.self))
    r.record("optionalSet", conforms(Set<Row>?.self))
    let reference: (Set<Row>?) -> Void = { check($0) }
    _ = reference
}
