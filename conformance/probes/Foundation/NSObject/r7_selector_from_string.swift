// SPDX-License-Identifier: Apache-2.0
// R7: NSSelectorFromString equality and name round trips.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func greet() {}
}

func probe_Foundation_NSObject_r7_selector_from_string(_ r: Recorder) {
    r.record("foo_eq_selector", NSSelectorFromString("foo") == Selector("foo"))
    r.record("greet_eq_hash_selector", NSSelectorFromString("greet") == #selector(Sub.greet))
    for s in ["setHeight", "setHeight:", "x:y:", "a b", "émoji:", "日本"] {
        r.record("round_trip_" + s, NSStringFromSelector(NSSelectorFromString(s)) == s)
    }
    r.record("colon_matters", NSSelectorFromString("setHeight") == NSSelectorFromString("setHeight:"))
}
