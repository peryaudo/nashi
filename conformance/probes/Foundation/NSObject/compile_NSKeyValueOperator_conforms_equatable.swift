// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: Equatable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_conforms_equatable(_ r: Recorder) {
func require<T: Equatable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueOperator.self)
    _ = f
    r.record("compiled", true)
}
