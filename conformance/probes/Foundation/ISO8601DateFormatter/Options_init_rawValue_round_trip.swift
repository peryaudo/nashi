// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_round_trip(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: ISO8601DateFormatter.Options.withFullDate.rawValue)
    r.record("rawValue", options.rawValue)
    r.record("isEmpty", options.isEmpty)
    r.record("equalsSameRawValue", options == ISO8601DateFormatter.Options(rawValue: ISO8601DateFormatter.Options.withFullDate.rawValue))
}
