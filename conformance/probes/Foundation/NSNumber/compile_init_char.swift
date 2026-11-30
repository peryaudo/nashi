// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_char(_ r: Recorder) {
    let f: (CChar) -> NSNumber = NSNumber.init(char:)
    _ = f
    r.record("compiled", true)
}
