// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_japanese(_ r: Recorder) {
    let v: NSCalendar.Identifier = .japanese; _ = v
    r.record("compiled", true)
}
