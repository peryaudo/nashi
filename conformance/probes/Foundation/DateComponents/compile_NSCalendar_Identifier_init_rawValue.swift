// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_Identifier_init_rawValue(_ r: Recorder) {
    let f: (String) -> NSCalendar.Identifier = { NSCalendar.Identifier(rawValue: $0) }; _ = f
    r.record("compiled", true)
}
