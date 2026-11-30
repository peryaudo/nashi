// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_int_init_truncating(_ r: Recorder) {
    let f: (NSNumber) -> Int = Int.init(truncating:)
    _ = f
    r.record("compiled", true)
}
