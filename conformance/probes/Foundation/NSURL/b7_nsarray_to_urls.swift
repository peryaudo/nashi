// SPDX-License-Identifier: Apache-2.0
// B7: NSArray of NSURL bridged to [URL].
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_nsarray_to_urls(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_n", false)
        return
    }
    let urls = NSArray(object: n) as? [URL]
    r.record("isNil", urls == nil)
    r.record("absoluteStrings", urls?.map { $0.absoluteString })
}
