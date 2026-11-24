// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_fragment_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/#frag%2Fx%20y") else {
        r.record("parsed", false)
        return
    }
    r.record("fragment", c.fragment)
    r.record("percentEncodedFragment", c.percentEncodedFragment)
}
