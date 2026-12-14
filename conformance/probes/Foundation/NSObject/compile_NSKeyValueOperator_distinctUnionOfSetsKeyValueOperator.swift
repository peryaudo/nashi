// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.distinctUnionOfSetsKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_distinctUnionOfSetsKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.distinctUnionOfSetsKeyValueOperator
    _ = f
    r.record("compiled", true)
}
