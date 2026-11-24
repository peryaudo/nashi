// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolveSymlinksInPath_not_a_file_url_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/./y") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.resolveSymlinksInPath()
    r.record("absoluteString", v.absoluteString)
}
