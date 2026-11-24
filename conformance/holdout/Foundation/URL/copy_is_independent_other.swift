// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_copy_is_independent_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x.txt") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deletePathExtension()
    r.record("original", u.absoluteString)
    r.record("copy", v.absoluteString)
}
