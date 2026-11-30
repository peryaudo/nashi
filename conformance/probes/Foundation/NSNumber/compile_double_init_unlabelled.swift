// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_double_init_unlabelled(_ r: Recorder) {
    let f: (NSNumber) -> Double = Double.init(_:)
    _ = f
    r.record("compiled", true)
}
