// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_false_password_unescaped_colon(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u:a:b@h", encodingInvalidCharacters: false) else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedUser", c.percentEncodedUser)
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("string", c.string)
}
