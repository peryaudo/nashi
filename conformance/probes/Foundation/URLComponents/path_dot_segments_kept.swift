// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_dot_segments_kept(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/a/./b/../c") else {
        r.record("parsed", false)
        return
    }
    r.record("path", c.path)
}
