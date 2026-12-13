// SPDX-License-Identifier: Apache-2.0
// U16: the class against the struct.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_data_version_class_match(_ r: Recorder) {
    r.record("same", NSTimeZone.timeZoneDataVersion == TimeZone.timeZoneDataVersion)
    r.record("empty", NSTimeZone.timeZoneDataVersion.isEmpty)
}
