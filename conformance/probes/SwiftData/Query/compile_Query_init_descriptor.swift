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
func probe_SwiftData_Query_compile_Query_init_descriptor(_ r: Recorder) {
    let check: @MainActor (FetchDescriptor<Row>, Transaction?, Animation) -> Void = { descriptor, transaction, animation in
        let _: Query<Row, [Row]> = Query(descriptor)
        let _: Query<Row, [Row]> = Query(descriptor, transaction: transaction)
        let _: Query<Row, [Row]> = Query(descriptor, animation: animation)
    }
    _ = check
    r.record("compiles", true)
}
