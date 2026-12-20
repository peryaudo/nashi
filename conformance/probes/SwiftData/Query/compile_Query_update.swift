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
func probe_SwiftData_Query_compile_Query_update(_ r: Recorder) {
    let check: @MainActor (Query<Row, [Row]>) -> Void = { query in
        var copy = query
        copy.update()
    }
    _ = check
    r.record("compiles", true)
}
