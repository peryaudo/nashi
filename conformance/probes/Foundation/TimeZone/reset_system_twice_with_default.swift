// SPDX-License-Identifier: Apache-2.0
// U20 with a default zone set.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_reset_system_twice_with_default(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    NSTimeZone.default = TimeZone(identifier: "Europe/London")!
    NSTimeZone.resetSystemTimeZone()
    NSTimeZone.resetSystemTimeZone()
    r.record("default", NSTimeZone.default.identifier)
    r.record("system", NSTimeZone.system.identifier)
    r.record("local", NSTimeZone.local.identifier)
}
