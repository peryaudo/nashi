// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_unsignedLongLong(_ r: Recorder) {
    let f: (UInt64) -> NSNumber = NSNumber.init(unsignedLongLong:)
    _ = f
    r.record("compiled", true)
}
