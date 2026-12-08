// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_property_relative_to_invalid_utf8_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a%FFb/") else {
        r.record("parsed", false)
        return
    }
    guard let u = URL(string: "c", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("path", u.path)
    r.record("relativePath", u.relativePath)
    r.record("absoluteString", u.absoluteString)
}
