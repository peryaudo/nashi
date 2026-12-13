// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_setter_valid_user(_ r: Recorder) {
    let o = NSURLComponents(string: "http://h/")!
    o.percentEncodedUser = "a%20b"
    r.record("user", o.percentEncodedUser)
}
