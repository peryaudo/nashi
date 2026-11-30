// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_init_integerLiteral(_ r: Recorder) {
    let f: (Int) -> NSNumber = NSNumber.init(integerLiteral:)
    _ = f
    r.record("compiled", true)
}
