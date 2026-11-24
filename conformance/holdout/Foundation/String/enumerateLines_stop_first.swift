// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_stop_first(_ r: Recorder) {
    var calls = 0
    "a\nb\nc".enumerateLines { _, stop in
        calls += 1
        stop = true
    }
    r.record("calls", calls)
}
