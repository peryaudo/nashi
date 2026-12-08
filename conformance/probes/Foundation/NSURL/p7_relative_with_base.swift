// SPDX-License-Identifier: Apache-2.0
// P7: resourceSpecifier of a relative URL with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p7_relative_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "c?d", relativeTo: base) else {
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
