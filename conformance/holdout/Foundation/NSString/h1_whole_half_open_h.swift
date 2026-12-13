// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h1_whole_half_open_h(_ r: Recorder) {
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    let strings = ["z", "o\u{308}", "🎈🎈", "日本"]
    r.record("ranges", strings.map { s in rng(NSRange(s.startIndex..<s.endIndex, in: s)) })
}
