// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_members_init_failable(_ r: Recorder) {
    r.record("bad", NSURLComponents(string: "http://a b") == nil)
    let o = NSURLComponents(url: URL(string: "https://example.com/x?y=1")!, resolvingAgainstBaseURL: false)
    r.record("host", o?.host)
    r.record("query", o?.query)
}
