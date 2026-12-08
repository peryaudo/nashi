// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListErrorMaximum: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListErrorMaximum(_ r: Recorder) {
    let v: Int = NSPropertyListErrorMaximum
    _ = v
    r.record("compiled", true)
}
