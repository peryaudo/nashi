// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.distinctUnionOfObjectsKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_distinctUnionOfObjectsKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.distinctUnionOfObjectsKeyValueOperator
    _ = f
    r.record("compiled", true)
}
