// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let n = ns("\u{1F600}!")
    let m = NSMutableString(string: "\u{1F600}!")
    let s = "\u{1F600}!"
    r.record("nsstring_equal", AnyHashable(n) == AnyHashable(s))
    r.record("mutable_equal", AnyHashable(m) == AnyHashable(s))
    r.record("set_count", Set<AnyHashable>([AnyHashable(n), AnyHashable(m), AnyHashable(s)]).count)
    var d: [AnyHashable: Int] = [:]
    d[AnyHashable(s)] = 1
    r.record("lookup_with_nsstring", d[AnyHashable(n)] ?? -1)
    r.record("hash_equal", AnyHashable(n).hashValue == AnyHashable(s).hashValue)
    r.record("spellings_equal", AnyHashable(ns("A\u{30A}")) == AnyHashable("\u{C5}"))
}
