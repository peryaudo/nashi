// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_authority_with_relative_path(_ r: Recorder) {
    var c = URLComponents()
    c.host = "example.com"
    c.path = "x/y"
    r.record("stringIsNil", c.string == nil)
}
