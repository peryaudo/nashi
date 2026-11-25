// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_unlisted_bit(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: 1 << 20)
    r.record("rawValueKept", options.rawValue == 1 << 20)
    r.record("isEmpty", options.isEmpty)
    r.record("containsYear", options.contains(.withYear))
    r.record("insideInternetDateTime", ISO8601DateFormatter.Options.withInternetDateTime.contains(options))
}
