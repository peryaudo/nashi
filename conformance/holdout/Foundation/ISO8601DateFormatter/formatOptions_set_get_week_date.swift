// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe formatOptions_set_get, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_set_get_week_date(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let options: ISO8601DateFormatter.Options = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    f.formatOptions = options
    r.record("readsBack", f.formatOptions == options)
    r.record("rawValueEqual", f.formatOptions.rawValue == options.rawValue)
}
