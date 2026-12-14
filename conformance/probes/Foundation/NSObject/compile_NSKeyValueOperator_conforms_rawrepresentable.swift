// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_conforms_rawrepresentable(_ r: Recorder) {
func require<T: RawRepresentable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueOperator.self)
    _ = f
    r.record("compiled", true)
}
