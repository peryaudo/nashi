// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCalendar.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_NSCalendar_copy_with(_ r: Recorder) {
    let copy: (NSCalendar) -> (NSZone?) -> Any = NSCalendar.copy(with:)
    _ = copy
    r.record("compiles", true)
}
