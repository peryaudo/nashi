// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_pointerValue(_ r: Recorder) {
    let path: KeyPath<NSValue, UnsafeMutableRawPointer?> = \NSValue.pointerValue
    _ = path
    r.record("compiled", true)
}
