// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_floatLiteral(_ r: Recorder) {
    let f: (Double) -> NSNumber = NSNumber.init(floatLiteral:)
    _ = f
    r.record("compiled", true)
}
