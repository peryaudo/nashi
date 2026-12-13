// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.==(_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSKeyValueOperator_op_equal(_ r: Recorder) {
let f: (NSKeyValueOperator, NSKeyValueOperator) -> Bool = (==)
    _ = f
    r.record("compiled", true)
}
