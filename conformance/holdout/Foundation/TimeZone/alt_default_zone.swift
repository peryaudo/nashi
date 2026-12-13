// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_default_zone(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    NSTimeZone.default = TimeZone(secondsFromGMT: -18000)!
    NSTimeZone.resetSystemTimeZone()
    r.record("default", NSTimeZone.default.identifier)
    r.record("local", NSTimeZone.local.identifier)
    r.record("system", NSTimeZone.system.identifier)
    r.record("current", TimeZone.current.identifier)
    r.record("autoupdating", TimeZone.autoupdatingCurrent.identifier)
    r.record("systemIsCurrent", NSTimeZone.system == TimeZone.current)
}
