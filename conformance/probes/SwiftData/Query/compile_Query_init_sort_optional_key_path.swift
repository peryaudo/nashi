// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Row {
    var name: String = ""
    var note: String?
    init() {}
}

@MainActor
func probe_SwiftData_Query_compile_Query_init_sort_optional_key_path(_ r: Recorder) {
    let check: @MainActor (Predicate<Row>?, Transaction?) -> Void = { filter, transaction in
        let _: Query<Row, [Row]> = Query(filter: filter, sort: \Row.note, order: .reverse, transaction: transaction)
        let _: Query<Row, [Row]> = Query(sort: \Row.name)
    }
    _ = check
    r.record("compiles", true)
}
