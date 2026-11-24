// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_colon_in_first_path_segment(_ r: Recorder) {
    var c = URLComponents()
    c.path = "a:b/c"
    r.record("string", c.string)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
