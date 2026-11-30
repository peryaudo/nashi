// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_float(_ r: Recorder) {
    let f: (Float) -> NSNumber = NSNumber.init(float:)
    _ = f
    r.record("compiled", true)
}
