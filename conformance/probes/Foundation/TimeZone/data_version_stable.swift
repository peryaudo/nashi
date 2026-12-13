// SPDX-License-Identifier: Apache-2.0
// U16: the version after other calls.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_data_version_stable(_ r: Recorder) {
    let first = TimeZone.timeZoneDataVersion
    _ = TimeZone(identifier: "Asia/Tokyo")
    NSTimeZone.resetSystemTimeZone()
    r.record("same", first == TimeZone.timeZoneDataVersion)
}
