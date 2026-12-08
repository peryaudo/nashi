// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListReadStreamError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListReadStreamError(_ r: Recorder) {
    let v: Int = NSPropertyListReadStreamError
    _ = v
    r.record("compiled", true)
}
