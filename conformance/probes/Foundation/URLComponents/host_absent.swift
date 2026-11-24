// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "mailto:someone") else {
        r.record("parsed", false)
        return
    }
    r.record("hostIsNil", c.host == nil)
}
