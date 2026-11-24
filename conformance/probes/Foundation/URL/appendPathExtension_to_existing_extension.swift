// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_to_existing_extension(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b.tar") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("gz")
    r.record("absoluteString", v.absoluteString)
}
