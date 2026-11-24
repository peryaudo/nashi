// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletePathExtension_relative_two(_ r: Recorder) {
    guard let u = URL(string: "a/b.txt") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deletePathExtension()
    r.record("absoluteString", v.absoluteString)
}
