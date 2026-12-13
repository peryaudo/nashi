// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_coptic(_ r: Recorder) {
    let v: NSCalendar.Identifier = .coptic; _ = v
    r.record("compiled", true)
}
