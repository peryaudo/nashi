// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_percent_encoded_fragment(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h/p#a%20b")!
    r.record("get", o.percentEncodedFragment)
    r.record("fragment", o.fragment)
    o.percentEncodedFragment = "x%2Fy"
    r.record("set", o.percentEncodedFragment)
    r.record("fragmentAfter", o.fragment)
    r.record("string", o.string)
    o.percentEncodedFragment = nil
    r.record("nil", o.percentEncodedFragment)
    r.record("stringNil", o.string)
}
