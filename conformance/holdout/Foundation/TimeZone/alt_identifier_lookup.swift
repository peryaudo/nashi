// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_identifier_lookup(_ r: Recorder) {
    for input in ["Europe/Paris", "Asia/Rangoon", "US/Pacific", "Etc/GMT-9", "Etc/Zulu", "MST7MDT", "Europe/Atlantis"] {
        r.record(input, TimeZone(identifier: input)?.identifier)
    }
}
