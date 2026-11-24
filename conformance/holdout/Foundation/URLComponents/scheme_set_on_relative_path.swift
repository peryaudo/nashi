// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_set_on_relative_path(_ r: Recorder) {
    var c = URLComponents()
    c.path = "b/c"
    c.scheme = "a"
    r.record("string", c.string)
    r.record("reparsedPath", c.string.flatMap { URLComponents(string: $0) }?.path)
}
