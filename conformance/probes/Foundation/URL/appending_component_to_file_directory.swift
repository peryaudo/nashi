// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_to_file_directory(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "sub/leaf.txt")
    r.record("absoluteString", v.absoluteString)
}
