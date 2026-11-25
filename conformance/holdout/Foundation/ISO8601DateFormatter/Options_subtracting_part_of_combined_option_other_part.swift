// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe Options_subtracting_part_of_combined_option, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_subtracting_part_of_combined_option_other_part(_ r: Recorder) {
    let whole = ISO8601DateFormatter.Options.withInternetDateTime
    let part = ISO8601DateFormatter.Options.withFullDate
    let rest = whole.subtracting(part)
    r.record("restContainsPart", rest.contains(part))
    r.record("restPlusPartIsWhole", rest.union(part) == whole)
    r.record("intersectionIsPart", whole.intersection(part) == part)
}
