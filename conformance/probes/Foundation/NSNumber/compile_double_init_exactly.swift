// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_double_init_exactly(_ r: Recorder) {
    let f: (NSNumber) -> Double? = Double.init(exactly:)
    _ = f
    r.record("compiled", true)
}
