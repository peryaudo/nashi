// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_ReferenceType(_ r: Recorder) {
    let v: DateComponents.ReferenceType.Type = NSDateComponents.self
    _ = v
    r.record("compiled", true)
}
