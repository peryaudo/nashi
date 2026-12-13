// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_encoded_host(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h.example/p")!
    r.record("get", o.encodedHost)
    o.encodedHost = "xn--r8jz45g.jp"
    r.record("set", o.encodedHost)
    r.record("host", o.host)
    r.record("string", o.string)
    o.encodedHost = nil
    r.record("nil", o.encodedHost)
    r.record("stringNil", o.string)
}
