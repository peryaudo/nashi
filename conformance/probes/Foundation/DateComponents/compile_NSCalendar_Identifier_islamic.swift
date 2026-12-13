// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_islamic(_ r: Recorder) {
    let v: NSCalendar.Identifier = .islamic; _ = v
    r.record("compiled", true)
}
