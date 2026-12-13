// SPDX-License-Identifier: Apache-2.0
// U18.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_local_and_system_equality(_ r: Recorder) {
    r.record("localAuto", NSTimeZone.local == TimeZone.autoupdatingCurrent)
    r.record("systemCurrent", NSTimeZone.system == TimeZone.current)
    r.record("localSystem", NSTimeZone.local == NSTimeZone.system)
    r.record("localAutoHash", NSTimeZone.local.hashValue == TimeZone.autoupdatingCurrent.hashValue)
    r.record("systemCurrentHash", NSTimeZone.system.hashValue == TimeZone.current.hashValue)
}
