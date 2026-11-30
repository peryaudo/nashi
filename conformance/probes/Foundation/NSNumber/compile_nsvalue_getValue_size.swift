// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_getValue_size(_ r: Recorder) {
    let f: (NSValue) -> (UnsafeMutableRawPointer, Int) -> Void = NSValue.getValue(_:size:)
    _ = f
    r.record("compiled", true)
}
