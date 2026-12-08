// SPDX-License-Identifier: Apache-2.0
// B7: [URL: Int] as NSDictionary looked up with the bridged key.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b7_dictionary_lookup_bridged(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let d = [u: 1] as NSDictionary
    r.record("value", (d.object(forKey: u as NSURL) as? NSNumber)?.intValue)
}
