// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_ranges_port(_ r: Recorder) {
    let o = NSURLComponents(string: "https://u:p@h.example:8080/a%20b?q=1&r#f")!
    let h = o.rangeOfHost, p = o.rangeOfPort
    r.record("host", [h.location, h.length])
    r.record("port", [p.location, p.length])
}
