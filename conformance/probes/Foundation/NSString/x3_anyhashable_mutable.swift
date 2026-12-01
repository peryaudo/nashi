// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_mutable(_ r: Recorder) {
    let m = NSMutableString(string: "abc")
    r.record("equal", AnyHashable(m) == AnyHashable("abc"))
}
