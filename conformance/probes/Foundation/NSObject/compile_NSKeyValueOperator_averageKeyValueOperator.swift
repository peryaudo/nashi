// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.averageKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_averageKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.averageKeyValueOperator
    _ = f
    r.record("compiled", true)
}
