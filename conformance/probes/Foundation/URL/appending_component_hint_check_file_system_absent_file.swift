// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_hint_check_file_system_absent_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi-probe-absent/a") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "c", directoryHint: .checkFileSystem)
    r.record("absoluteString", v.absoluteString)
}
