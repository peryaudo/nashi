// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_struct_NSKeyValueOperator(_ r: Recorder) {
let f: NSKeyValueOperator.Type = NSKeyValueOperator.self
    _ = f
    r.record("compiled", true)
}
