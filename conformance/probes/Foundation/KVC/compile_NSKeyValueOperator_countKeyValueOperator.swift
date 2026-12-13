// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.countKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSKeyValueOperator_countKeyValueOperator(_ r: Recorder) {
let f: NSKeyValueOperator = NSKeyValueOperator.countKeyValueOperator
    _ = f
    r.record("compiled", true)
}
