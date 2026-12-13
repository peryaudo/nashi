// SPDX-License-Identifier: Apache-2.0
// U20.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_reset_system_zone(_ r: Recorder) {
    let before = NSTimeZone.system
    NSTimeZone.resetSystemTimeZone()
    r.record("system", NSTimeZone.system.identifier)
    r.record("current", TimeZone.current.identifier)
    r.record("equalsBefore", before == NSTimeZone.system)
}
