// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_data_version(_ r: Recorder) {
    let version = NSTimeZone.timeZoneDataVersion
    r.record("length", version.count)
    r.record("startsWithCentury", version.hasPrefix("20"))
    r.record("same", version == TimeZone.timeZoneDataVersion)
}
