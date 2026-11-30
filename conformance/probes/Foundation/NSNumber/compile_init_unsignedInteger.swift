// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_unsignedInteger(_ r: Recorder) {
    let f: (UInt) -> NSNumber = NSNumber.init(unsignedInteger:)
    _ = f
    r.record("compiled", true)
}
