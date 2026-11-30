// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_nonretainedObjectValue(_ r: Recorder) {
    let path: KeyPath<NSValue, Any?> = \NSValue.nonretainedObjectValue
    _ = path
    r.record("compiled", true)
}
