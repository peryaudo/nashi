// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_options_raw_values(_ r: Recorder) {
    let a: String.CompareOptions = NSString.CompareOptions.caseInsensitive
    let b: NSString.CompareOptions = a
    r.record("one_type", a == b)
    let all: [NSString.CompareOptions] = [.caseInsensitive, .literal, .backwards, .anchored, .numeric, .diacriticInsensitive, .widthInsensitive, .forcedOrdering]
    r.record("raw", all.map { Int($0.rawValue) })
    let pair: NSString.CompareOptions = [.caseInsensitive, .backwards]
    r.record("combination_raw", Int(pair.rawValue))
    r.record("combination_is_or", pair.rawValue == NSString.CompareOptions.caseInsensitive.rawValue | NSString.CompareOptions.backwards.rawValue)
    let none: NSString.CompareOptions = []
    r.record("empty_raw", Int(none.rawValue))
    r.record("init_rawValue_round_trip", all.map { NSString.CompareOptions(rawValue: $0.rawValue) == $0 })
}
