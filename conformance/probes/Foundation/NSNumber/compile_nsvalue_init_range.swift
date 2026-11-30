// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_init_range(_ r: Recorder) {
    let f: (NSRange) -> NSValue = NSValue.init(range:)
    _ = f
    r.record("compiled", true)
}
