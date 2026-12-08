// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_other(_ r: Recorder) {
    let s: NSSet = NSSet()
    _ = s
    r.record("compiled", true)
}
