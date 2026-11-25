// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe Options_insert_combined_option_over_one_part, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_insert_combined_option_over_other_part(_ r: Recorder) {
    var options: ISO8601DateFormatter.Options = [.withTime]
    let result = options.insert(.withFullTime)
    r.record("inserted", result.inserted)
    r.record("memberAfterInsertRawValueEqualsArgument", result.memberAfterInsert.rawValue == ISO8601DateFormatter.Options.withFullTime.rawValue)
    r.record("containsArgumentAfterwards", options.contains(.withFullTime))
}
