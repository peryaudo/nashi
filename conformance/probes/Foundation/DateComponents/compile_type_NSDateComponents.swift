// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_type_NSDateComponents(_ r: Recorder) {
    let v: NSDateComponents.Type = NSDateComponents.self
    _ = v
    r.record("compiled", true)
}
