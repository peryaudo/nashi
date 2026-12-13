// SPDX-License-Identifier: Apache-2.0
// K4: whether the method of a subclass's override is what the convenience method calls.
import Foundation
import ProbeKit

final class PE_k4_override_first_match_Regex: NSRegularExpression, @unchecked Sendable {
    var calls = 0
    override func enumerateMatches(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange, using block: (NSTextCheckingResult?, NSRegularExpression.MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void) {
        calls += 1
    }
}

func probe_Foundation_NSRegularExpression_k4_override_first_match(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    guard let re = try? PE_k4_override_first_match_Regex(pattern: "a") else { r.record("created", false); return }
    r.record("found", re.firstMatch(in: "aXa", range: full("aXa")) != nil)
    r.record("override_calls", re.calls)
}
