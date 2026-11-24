// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_double_slash_path_without_authority(_ r: Recorder) {
    var c = URLComponents()
    c.path = "//x/y"
    r.record("stringIsNil", c.string == nil)
}
