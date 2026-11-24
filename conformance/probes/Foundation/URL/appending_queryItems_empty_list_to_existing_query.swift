// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_queryItems_empty_list_to_existing_query(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a?x=1") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(queryItems: [])
    r.record("absoluteString", v.absoluteString)
}
