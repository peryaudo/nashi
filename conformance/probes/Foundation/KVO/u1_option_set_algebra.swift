// SPDX-License-Identifier: Apache-2.0
// The options as an option set: union, contains, intersection, empty.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_option_set_algebra(_ r: Recorder) {
    let both: NSKeyValueObservingOptions = [.new, .old]
    r.record("union_raw", Int(both.rawValue))
    r.record("empty_raw", Int(NSKeyValueObservingOptions([]).rawValue))
    r.record("has_new", both.contains(.new))
    r.record("has_prior", both.contains(.prior))
    r.record("intersection_raw", Int(both.intersection([.old, .initial]).rawValue))
    r.record("from_raw_equals", NSKeyValueObservingOptions(rawValue: both.rawValue) == both)
}
