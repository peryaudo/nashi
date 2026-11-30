// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_short(_ r: Recorder) {
    let f: (Int16) -> NSNumber = NSNumber.init(short:)
    _ = f
    r.record("compiled", true)
}
