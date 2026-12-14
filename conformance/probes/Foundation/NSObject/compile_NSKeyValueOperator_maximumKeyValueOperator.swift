// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.maximumKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_maximumKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.maximumKeyValueOperator
    _ = f
    r.record("compiled", true)
}
