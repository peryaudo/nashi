// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.sumKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_sumKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.sumKeyValueOperator
    _ = f
    r.record("compiled", true)
}
