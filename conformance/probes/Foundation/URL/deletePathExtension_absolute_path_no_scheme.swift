// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletePathExtension_absolute_path_no_scheme(_ r: Recorder) {
    guard let u = URL(string: "/a.txt") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deletePathExtension()
    r.record("absoluteString", v.absoluteString)
}
