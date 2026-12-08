// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_URLComponents_colon_in_password(_ r: Recorder) {
    guard let u = URL(string: "http://u:p:q@example.com/") else {
        r.record("parsed", false)
        return
    }
    let c = URLComponents(url: u, resolvingAgainstBaseURL: false)
    r.record("isNil", c == nil)
    r.record("user", c?.user)
    r.record("password", c?.password)
}
