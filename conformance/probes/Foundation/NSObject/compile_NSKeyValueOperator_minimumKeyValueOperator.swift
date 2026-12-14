// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.minimumKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_minimumKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.minimumKeyValueOperator
    _ = f
    r.record("compiled", true)
}
