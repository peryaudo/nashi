// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_path_to_no_path_with_query(_ r: Recorder) {
    guard let u = URL(string: "http://example.com?q") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(path: "c")
    r.record("absoluteString", v.absoluteString)
}
