// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_init_identifier(_ r: Recorder) {
    let f: (NSCalendar.Identifier) -> NSCalendar? = { NSCalendar(identifier: $0) }; _ = f
    r.record("compiled", true)
}
