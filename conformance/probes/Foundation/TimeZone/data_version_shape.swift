// SPDX-License-Identifier: Apache-2.0
// U16: the form of the string. The version itself is the host's data and is not recorded.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_data_version_shape(_ r: Recorder) {
    let version = TimeZone.timeZoneDataVersion
    let characters = Array(version)
    r.record("length", characters.count)
    r.record("yearDigits", characters.prefix(4).allSatisfy { $0.isASCII && $0.isNumber })
    r.record("lettersAfter", characters.dropFirst(4).allSatisfy { $0.isASCII && $0.isLowercase })
}
