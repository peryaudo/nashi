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
func probe_SwiftData_Query_compile_conformances_Query(_ r: Recorder) {
    let check: @MainActor (Query<Row, [Row]>) -> Void = { query in
        func requireSendable<T: Sendable>(_: T) {}
        func requireMetatype<T: SendableMetatype>(_: T.Type) {}
        requireSendable(query)
        requireMetatype(Query<Row, [Row]>.self)
    }
    _ = check
    r.record("compiles", true)
}
