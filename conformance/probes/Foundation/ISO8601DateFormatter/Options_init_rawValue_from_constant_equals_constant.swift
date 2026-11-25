// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_from_constant_equals_constant(_ r: Recorder) {
    let made = ISO8601DateFormatter.Options(rawValue: ISO8601DateFormatter.Options.withInternetDateTime.rawValue)
    r.record("equal", made == .withInternetDateTime)
    r.record("containsFullDate", made.contains(.withFullDate))
}
