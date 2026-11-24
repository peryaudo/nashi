// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_non_ascii_host(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://b\u{FC}cher.example/") == nil)
    guard let c = URLComponents(string: "http://b\u{FC}cher.example/") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("encodedHost", c.encodedHost)
    r.record("string", c.string)
}
