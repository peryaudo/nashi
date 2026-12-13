// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponentUndefined(_ r: Recorder) {
    let v: Int = NSDateComponentUndefined
    _ = v
    r.record("compiled", true)
}
