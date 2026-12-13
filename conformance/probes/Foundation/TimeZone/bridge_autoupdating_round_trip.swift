// SPDX-License-Identifier: Apache-2.0
// U36.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_autoupdating_round_trip(_ r: Recorder) {
    let object = TimeZone.autoupdatingCurrent as NSTimeZone
    r.record("name", object.name)
    r.record("back", (object as TimeZone) == TimeZone.autoupdatingCurrent)
    r.record("local", (NSTimeZone.local as NSTimeZone) as TimeZone == TimeZone.autoupdatingCurrent)
    r.record("localValue", NSTimeZone.local == TimeZone.autoupdatingCurrent)
}
