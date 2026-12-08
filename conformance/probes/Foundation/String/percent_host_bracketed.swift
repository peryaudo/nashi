// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_host_bracketed(_ r: Recorder) {
    for s in ["[::1]", "[fe80::a b]", "[v1.x:y]", "[]", "[[x]]", "[a/b@c]"] {
        r.record(s, s.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed))
    }
}
