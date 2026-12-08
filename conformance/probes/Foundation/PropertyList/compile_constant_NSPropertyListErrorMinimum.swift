// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListErrorMinimum: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListErrorMinimum(_ r: Recorder) {
    let v: Int = NSPropertyListErrorMinimum
    _ = v
    r.record("compiled", true)
}
