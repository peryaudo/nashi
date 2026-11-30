// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_init_pointer(_ r: Recorder) {
    let f: (UnsafeRawPointer?) -> NSValue = NSValue.init(pointer:)
    _ = f
    r.record("compiled", true)
}
