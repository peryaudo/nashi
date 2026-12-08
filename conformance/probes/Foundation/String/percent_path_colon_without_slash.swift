// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_path_colon_without_slash(_ r: Recorder) {
    for s in ["a:b", ":", "a:b:c", "x:", ":y", "dir:name.txt"] {
        r.record(s, s.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
    }
}
