// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_unsignedShort(_ r: Recorder) {
    let f: (UInt16) -> NSNumber = NSNumber.init(unsignedShort:)
    _ = f
    r.record("compiled", true)
}
