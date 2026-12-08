// SPDX-License-Identifier: Apache-2.0
// A5: deletingLastPathComponent applied four times from /a/b.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a5_repeated_past_root(_ r: Recorder) {
    var current: URL? = URL(string: "http://example.com/a/b")
    var steps: [String?] = []
    for _ in 0..<4 {
        guard let c = current else {
            steps.append(nil)
            continue
        }
        current = (c as NSURL).deletingLastPathComponent
        steps.append(current?.absoluteString)
    }
    r.record("steps", steps)
}
