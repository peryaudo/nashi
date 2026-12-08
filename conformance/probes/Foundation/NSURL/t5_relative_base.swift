// SPDX-License-Identifier: Apache-2.0
// T5: the text forms of an NSURL against its description.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t5_relative_base(_ r: Recorder) {
    guard let n = NSURL(string: "c?d", relativeTo: URL(string: "http://example.com/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    let d = n.description
    r.record("description", d)
    r.record("debugDescription", n.debugDescription)
    r.record("stringDescribing", String(describing: n))
    r.record("interpolation", "\(n)")
    r.record("stringReflecting", String(reflecting: n))
    r.record("describingIsDescription", String(describing: n) == d)
    r.record("interpolationIsDescription", "\(n)" == d)
    r.record("reflectingIsDebugDescription", String(reflecting: n) == n.debugDescription)
    r.record("url_description", (n as URL).description)
}
