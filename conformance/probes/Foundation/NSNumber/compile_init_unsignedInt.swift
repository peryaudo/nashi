// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_unsignedInt(_ r: Recorder) {
    let f: (UInt32) -> NSNumber = NSNumber.init(unsignedInt:)
    _ = f
    r.record("compiled", true)
}
