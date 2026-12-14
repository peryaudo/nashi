// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.unionOfObjectsKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_unionOfObjectsKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.unionOfObjectsKeyValueOperator
    _ = f
    r.record("compiled", true)
}
