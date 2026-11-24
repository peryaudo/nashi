// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/file") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("txt")
    r.record("absoluteString", v.absoluteString)
}
