// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.unionOfSetsKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_unionOfSetsKeyValueOperator(_ r: Recorder) {
    let f: NSKeyValueOperator = NSKeyValueOperator.unionOfSetsKeyValueOperator
    _ = f
    r.record("compiled", true)
}
