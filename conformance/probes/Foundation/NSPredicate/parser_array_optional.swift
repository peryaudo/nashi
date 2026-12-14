// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_array_optional(_ r: Recorder) {
    let format = "SELF == 2"
    r.record("nil", NSPredicate(format: format, argumentArray: nil).predicateFormat)
    r.record("empty", NSPredicate(format: format, argumentArray: []).predicateFormat)
    r.record("variadic", NSPredicate(format: format).predicateFormat)
}
