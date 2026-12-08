// SPDX-License-Identifier: Apache-2.0
// B7: [URL: Int] as NSDictionary looked up with an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_dictionary_lookup_nsurl(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let d = [u: 1] as NSDictionary
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("value", (d.object(forKey: n) as? NSNumber)?.intValue)
}
