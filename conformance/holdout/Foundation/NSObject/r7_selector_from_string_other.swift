// SPDX-License-Identifier: Apache-2.0
// R7: as r7_selector_from_string, with other names.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_r7_selector_from_string_other(_ r: Recorder) {
    r.record("isEqual_selector", NSSelectorFromString("isEqual:") == #selector(NSObject.isEqual(_:)))
    r.record("never_seen_twice", NSSelectorFromString("neverSeenNashi:") == NSSelectorFromString("neverSeenNashi:"))
    r.record("case_matters", NSSelectorFromString("Foo") == NSSelectorFromString("foo"))
    for s in ["a", "a:b:c:", ":", "with space:"] {
        r.record("round_trip_" + s, NSStringFromSelector(NSSelectorFromString(s)))
    }
}
