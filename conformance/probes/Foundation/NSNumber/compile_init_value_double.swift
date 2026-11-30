// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_value_double(_ r: Recorder) {
    let f: (Double) -> NSNumber = NSNumber.init(value:)
    _ = f
    r.record("compiled", true)
}
