// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}

private func checkCollection<C: RelationshipCollection>(_ collection: C) where C.PersistentElement == Row {
    let _: Row.Type = C.PersistentElement.self
}
@MainActor
func probe_SwiftData_Store_compile_relationship_collection(_ r: Recorder) {
    let check: ([Row], [Row]?) -> Void = { array, optional in
        checkCollection(array)
        checkCollection(optional)
    }
    _ = check
    r.record("compiles", true)
}
