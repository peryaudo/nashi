// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCalendar:NSCopying.
import Foundation
import ProbeKit

private func requiresNSCopying<T: NSCopying>(_: T.Type) {}

func probe_Foundation_Calendar_compile_conforms_NSCalendar_NSCopying(_ r: Recorder) {
    requiresNSCopying(NSCalendar.self)
    r.record("compiles", true)
}
