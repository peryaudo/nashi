// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_component_hint_check_file_system_http(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(component: "c", directoryHint: .checkFileSystem)
    r.record("absoluteString", v.absoluteString)
}
