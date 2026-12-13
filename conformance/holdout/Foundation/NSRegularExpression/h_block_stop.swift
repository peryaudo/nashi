// SPDX-License-Identifier: Apache-2.0
// stop after the second call.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_block_stop(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"\w"#) else { r.record("created", false); return }
    var calls = 0
    re.enumerateMatches(in: "abcdef", range: full("abcdef")) { _, _, stop in
        calls += 1
        if calls == 2 { stop.pointee = true }
    }
    r.record("calls", calls)
}
