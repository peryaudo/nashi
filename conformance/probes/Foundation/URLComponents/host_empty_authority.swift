// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_empty_authority(_ r: Recorder) {
    guard let c = URLComponents(string: "file:///dir/x") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("hostIsNil", c.host == nil)
}
