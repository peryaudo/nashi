// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_value_forComponent(_ r: Recorder) {
    let f: (NSDateComponents) -> (NSCalendar.Unit) -> Int = NSDateComponents.value(forComponent:)
    _ = f
    r.record("compiled", true)
}
