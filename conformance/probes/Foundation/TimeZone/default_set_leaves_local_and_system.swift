// SPDX-License-Identifier: Apache-2.0
// U19.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_default_set_leaves_local_and_system(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    NSTimeZone.default = TimeZone(identifier: "Asia/Tokyo")!
    r.record("default", NSTimeZone.default.identifier)
    r.record("local", NSTimeZone.local.identifier)
    r.record("system", NSTimeZone.system.identifier)
    r.record("autoupdating", TimeZone.autoupdatingCurrent.identifier)
}
