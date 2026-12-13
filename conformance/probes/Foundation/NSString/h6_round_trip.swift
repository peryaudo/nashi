// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h6_round_trip(_ r: Recorder) {
    let s = "a😀b"
    let i = s.firstIndex(of: "😀")!
    let range = i..<s.index(after: i)
    let back = Range(NSRange(range, in: s), in: s)
    r.record("same", back == range)
}
