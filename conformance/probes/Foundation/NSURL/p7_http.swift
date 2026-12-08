// SPDX-License-Identifier: Apache-2.0
// P7: resourceSpecifier, and whether scheme:resourceSpecifier is absoluteString.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p7_http(_ r: Recorder) {
    guard let n = NSURL(string: "http://www.example.com/index.html?key1=value1#jumplink") else {
        r.record("unwrapped_n", false)
        return
    }
    let a: String? = n.absoluteString
    r.record("resourceSpecifier", n.resourceSpecifier)
    r.record("scheme", n.scheme)
    r.record("absoluteString", a)
    if let sc = n.scheme, let rs = n.resourceSpecifier, let a {
        r.record("schemeColonSpecifierIsAbsolute", sc + ":" + rs == a)
    }
}
