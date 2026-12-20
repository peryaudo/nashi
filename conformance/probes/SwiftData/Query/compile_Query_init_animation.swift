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
func probe_SwiftData_Query_compile_Query_init_animation(_ r: Recorder) {
    let check: @MainActor (Predicate<Row>?, Animation) -> Void = { filter, animation in
        let _: Query<Row, [Row]> = Query(filter: filter, sort: [SortDescriptor(\Row.name)], animation: animation)
        let _: Query<Row, [Row]> = Query(filter: filter, sort: \Row.name, order: .reverse, animation: animation)
        let _: Query<Row, [Row]> = Query(filter: filter, sort: \Row.note, animation: animation)
    }
    _ = check
    r.record("compiles", true)
}
