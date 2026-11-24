// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_then_pathExtension(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/dir/") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("d")
    r.record("pathExtension", v.pathExtension)
    r.record("lastPathComponent", v.lastPathComponent)
}
