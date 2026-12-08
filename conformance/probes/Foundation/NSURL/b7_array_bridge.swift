// SPDX-License-Identifier: Apache-2.0
// B7: [URL] bridged to NSArray.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_array_bridge(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let array = [u] as NSArray
    let first = array.firstObject
    r.record("isNSURL", first is NSURL)
    r.record("absoluteString", absText(first as? NSURL))
}
