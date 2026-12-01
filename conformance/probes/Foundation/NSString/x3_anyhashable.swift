// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let n = ns("abc")
    let m = NSMutableString(string: "abc")
    let s = "abc"
    r.record("nsstring_equal", AnyHashable(n) == AnyHashable(s))
    r.record("mutable_equal", AnyHashable(m) == AnyHashable(s))
    r.record("set_count", Set<AnyHashable>([AnyHashable(n), AnyHashable(m), AnyHashable(s)]).count)
    var d: [AnyHashable: Int] = [:]
    d[AnyHashable(s)] = 1
    r.record("lookup_with_nsstring", d[AnyHashable(n)] ?? -1)
    r.record("hash_equal", AnyHashable(n).hashValue == AnyHashable(s).hashValue)
    r.record("spellings_equal", AnyHashable(ns("\u{E9}")) == AnyHashable("e\u{301}"))
}
