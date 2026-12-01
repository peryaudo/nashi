// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g8_range_hashable(_ r: Recorder) {
    let a = NSRange(location: 1, length: 2)
    let b = NSRange(location: 1, length: 2)
    let c = NSRange(location: 2, length: 1)
    r.record("hash_equal", a.hashValue == b.hashValue)
    r.record("set_count", Set([a, b, c]).count)
    var d: [NSRange: String] = [:]
    d[a] = "first"
    d[c] = "second"
    r.record("lookup", [d[b] ?? "<none>", d[c] ?? "<none>", d[NSRange(location: 9, length: 9)] ?? "<none>"])
}
