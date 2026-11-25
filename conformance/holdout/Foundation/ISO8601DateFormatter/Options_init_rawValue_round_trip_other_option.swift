// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe Options_init_rawValue_round_trip, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_round_trip_other_option(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: ISO8601DateFormatter.Options.withTime.rawValue | ISO8601DateFormatter.Options.withTimeZone.rawValue)
    r.record("rawValue", options.rawValue)
    r.record("isEmpty", options.isEmpty)
    r.record("equalsSameRawValue", options == ISO8601DateFormatter.Options(rawValue: ISO8601DateFormatter.Options.withTime.rawValue | ISO8601DateFormatter.Options.withTimeZone.rawValue))
}
