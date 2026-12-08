// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListReadCorruptError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListReadCorruptError(_ r: Recorder) {
    let v: Int = NSPropertyListReadCorruptError
    _ = v
    r.record("compiled", true)
}
