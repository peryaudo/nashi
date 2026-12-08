// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull.init(), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull_init_other(_ r: Recorder) {
    let n: NSNull = NSNull()
    _ = n
    r.record("compiled", true)
}
