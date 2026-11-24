// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "/only/a/path") else {
        r.record("parsed", false)
        return
    }
    r.record("schemeIsNil", c.scheme == nil)
}
