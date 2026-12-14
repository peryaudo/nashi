// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.distinctUnionOfArraysKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_distinctUnionOfArraysKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.distinctUnionOfArraysKeyValueOperator
    _ = f
    r.record("compiled", true)
}
