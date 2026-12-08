// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_host_brackets_unpaired(_ r: Recorder) {
    for s in ["[::1", "::1]", "a[::1]", "[::1]a", "[", "]", "x:y"] {
        r.record(s, s.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed))
    }
}
