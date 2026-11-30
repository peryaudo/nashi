// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_booleanLiteral(_ r: Recorder) {
    let f: (Bool) -> NSNumber = NSNumber.init(booleanLiteral:)
    _ = f
    r.record("compiled", true)
}
