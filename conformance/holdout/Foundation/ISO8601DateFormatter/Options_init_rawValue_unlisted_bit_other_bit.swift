// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe Options_init_rawValue_unlisted_bit, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_unlisted_bit_other_bit(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: 1 << 27)
    r.record("rawValueKept", options.rawValue == 1 << 27)
    r.record("isEmpty", options.isEmpty)
    r.record("containsYear", options.contains(.withYear))
    r.record("insideInternetDateTime", ISO8601DateFormatter.Options.withInternetDateTime.contains(options))
}
