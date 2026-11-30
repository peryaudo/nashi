// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_int(_ r: Recorder) {
    let f: (Int32) -> NSNumber = NSNumber.init(int:)
    _ = f
    r.record("compiled", true)
}
