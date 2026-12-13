// SPDX-License-Identifier: Apache-2.0
// U28: copying the autoupdating zone.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_copy_of_local(_ r: Recorder) {
    let zone = TimeZone.autoupdatingCurrent as NSTimeZone
    let copy = zone.copy() as! NSTimeZone
    r.record("name", copy.name)
    r.record("equalsAutoupdating", (copy as TimeZone) == TimeZone.autoupdatingCurrent)
}
