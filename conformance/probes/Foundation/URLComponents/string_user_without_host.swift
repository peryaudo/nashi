// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_user_without_host(_ r: Recorder) {
    var c = URLComponents()
    c.user = "user"
    r.record("string", c.string)
    r.record("host", c.host)
}
