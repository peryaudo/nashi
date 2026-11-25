// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_set_get(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let options: ISO8601DateFormatter.Options = [.withFullDate, .withDashSeparatorInDate]
    f.formatOptions = options
    r.record("readsBack", f.formatOptions == options)
    r.record("rawValueEqual", f.formatOptions.rawValue == options.rawValue)
}
