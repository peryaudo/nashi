// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_value_int32(_ r: Recorder) {
    let f: (Int32) -> NSNumber = NSNumber.init(value:)
    _ = f
    r.record("compiled", true)
}
