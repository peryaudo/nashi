// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_file_false_other(_ r: Recorder) {
    guard let u = URL(string: "file:///probe/dir/") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("leaf.txt", isDirectory: false)
    r.record("absoluteString", v.absoluteString)
}
