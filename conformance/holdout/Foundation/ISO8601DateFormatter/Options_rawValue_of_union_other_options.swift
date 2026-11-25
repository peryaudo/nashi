// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe Options_rawValue_of_union, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_rawValue_of_union_other_options(_ r: Recorder) {
    let first = ISO8601DateFormatter.Options.withDay
    let second = ISO8601DateFormatter.Options.withFractionalSeconds
    let both: ISO8601DateFormatter.Options = [first, second]
    r.record("rawValueIsBitwiseOr", both.rawValue == first.rawValue | second.rawValue)
    r.record("unionEqualsLiteral", first.union(second) == both)
}
