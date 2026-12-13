// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_percent_encoded_password(_ r: Recorder) {
    let o = NSURLComponents(string: "https://u:p%20w@h/p")!
    r.record("get", o.percentEncodedPassword)
    r.record("password", o.password)
    o.percentEncodedPassword = "q%3Ar"
    r.record("set", o.percentEncodedPassword)
    r.record("passwordAfter", o.password)
    r.record("string", o.string)
    o.percentEncodedPassword = nil
    r.record("nil", o.percentEncodedPassword)
    r.record("stringNil", o.string)
}
