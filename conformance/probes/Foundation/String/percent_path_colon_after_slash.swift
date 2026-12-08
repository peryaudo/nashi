// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_path_colon_after_slash(_ r: Recorder) {
    for s in ["a/b:c", "/:", "x/y/z:w:v", "/a:b/c:d"] {
        r.record(s, s.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
    }
}
