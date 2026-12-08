// SPDX-License-Identifier: Apache-2.0
// Q7: n.copy(with: nil) of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q7_copy_with_file(_ r: Recorder) {
    let n = NSURL(fileURLWithPath: "/nashi/a", isDirectory: false)
    let c = n.copy(with: nil)
    r.record("isNSURL", c is NSURL)
    if let m = c as? NSURL {
        r.record("same", m === n)
        r.record("isEqual", m.isEqual(n))
        r.record("hashEqual", m.hash == n.hash)
        r.record("relativeString", m.relativeString)
        r.record("base_absoluteString", m.baseURL?.absoluteString)
    }
}
