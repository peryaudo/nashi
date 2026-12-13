// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_type_DateComponents(_ r: Recorder) {
    let v: DateComponents.Type = DateComponents.self
    _ = v
    r.record("compiled", true)
}
