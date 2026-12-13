// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSKeyValueOperator_rawValue(_ r: Recorder) {
let f: (NSKeyValueOperator) -> String = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
