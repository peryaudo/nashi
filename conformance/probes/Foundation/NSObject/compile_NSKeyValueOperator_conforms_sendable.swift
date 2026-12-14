// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: Sendable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_conforms_sendable(_ r: Recorder) {
func require<T: Sendable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueOperator.self)
    _ = f
    r.record("compiled", true)
}
