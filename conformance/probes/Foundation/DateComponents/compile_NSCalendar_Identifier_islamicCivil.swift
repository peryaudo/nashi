// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_islamicCivil(_ r: Recorder) {
    let v: NSCalendar.Identifier = .islamicCivil; _ = v
    r.record("compiled", true)
}
