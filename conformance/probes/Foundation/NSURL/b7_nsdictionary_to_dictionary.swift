// SPDX-License-Identifier: Apache-2.0
// B7: NSDictionary keyed by NSURL bridged to [URL: Int].
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_nsdictionary_to_dictionary(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let d = NSDictionary(object: NSNumber(value: 1), forKey: n) as? [URL: Int]
    r.record("isNil", d == nil)
    r.record("value", d?[URL(string: "http://example.com/a")!])
}
