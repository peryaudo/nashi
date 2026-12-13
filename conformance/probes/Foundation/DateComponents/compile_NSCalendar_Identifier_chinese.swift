// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_chinese(_ r: Recorder) {
    let v: NSCalendar.Identifier = .chinese; _ = v
    r.record("compiled", true)
}
