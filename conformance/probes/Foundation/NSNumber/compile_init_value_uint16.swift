// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_value_uint16(_ r: Recorder) {
    let f: (UInt16) -> NSNumber = NSNumber.init(value:)
    _ = f
    r.record("compiled", true)
}
