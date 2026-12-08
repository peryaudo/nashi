// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListReadUnknownVersionError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListReadUnknownVersionError(_ r: Recorder) {
    let v: Int = NSPropertyListReadUnknownVersionError
    _ = v
    r.record("compiled", true)
}
