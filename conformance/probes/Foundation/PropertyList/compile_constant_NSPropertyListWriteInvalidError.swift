// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPropertyListWriteInvalidError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_constant_NSPropertyListWriteInvalidError(_ r: Recorder) {
    let v: Int = NSPropertyListWriteInvalidError
    _ = v
    r.record("compiled", true)
}
