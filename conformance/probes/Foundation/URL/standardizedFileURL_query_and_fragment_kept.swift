// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardizedFileURL_query_and_fragment_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/../b?x=/./y#/../z") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardizedFileURL
    r.record("absoluteString", v.absoluteString)
}
