// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_conforms_hashable(_ r: Recorder) {
func require<T: Hashable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueOperator.self)
    _ = f
    r.record("compiled", true)
}
