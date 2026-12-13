// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_user_password_setters(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h/p")!
    o.user = "a b"
    o.password = "c:d"
    r.record("user", o.user)
    r.record("percentEncodedUser", o.percentEncodedUser)
    r.record("password", o.password)
    r.record("percentEncodedPassword", o.percentEncodedPassword)
    r.record("string", o.string)
    o.user = nil
    o.password = nil
    r.record("userNil", o.user)
    r.record("passwordNil", o.password)
    r.record("stringNil", o.string)
}
