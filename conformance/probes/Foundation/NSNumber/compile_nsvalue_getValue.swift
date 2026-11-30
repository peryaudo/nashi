// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_getValue(_ r: Recorder) {
    let f: (NSValue) -> (UnsafeMutableRawPointer) -> Void = NSValue.getValue(_:)
    _ = f
    r.record("compiled", true)
}
