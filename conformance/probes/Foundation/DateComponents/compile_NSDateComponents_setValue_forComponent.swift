// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_setValue_forComponent(_ r: Recorder) {
    let f: (NSDateComponents) -> (Int, NSCalendar.Unit) -> Void = NSDateComponents.setValue(_:forComponent:)
    _ = f
    r.record("compiled", true)
}
