// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_unsignedChar(_ r: Recorder) {
    let f: (UInt8) -> NSNumber = NSNumber.init(unsignedChar:)
    _ = f
    r.record("compiled", true)
}
