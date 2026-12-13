// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_ISO8601(_ r: Recorder) {
    let v: NSCalendar.Identifier = .ISO8601; _ = v
    r.record("compiled", true)
}
