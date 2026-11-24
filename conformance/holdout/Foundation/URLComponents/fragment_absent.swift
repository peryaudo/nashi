// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_fragment_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?q") else {
        r.record("parsed", false)
        return
    }
    r.record("fragmentIsNil", c.fragment == nil)
}
