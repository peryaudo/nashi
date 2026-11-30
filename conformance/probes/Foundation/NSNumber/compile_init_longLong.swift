// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_longLong(_ r: Recorder) {
    let f: (Int64) -> NSNumber = NSNumber.init(longLong:)
    _ = f
    r.record("compiled", true)
}
