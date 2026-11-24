// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPath_after_path_set(_ r: Recorder) {
    var c = URLComponents()
    c.path = "a b"
    r.record("percentEncodedPath", c.percentEncodedPath)
}
