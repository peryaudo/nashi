// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_supportsSecureCoding(_ r: Recorder) {
    let v: Bool = NSDateComponents.supportsSecureCoding
    _ = v
    r.record("compiled", true)
}
