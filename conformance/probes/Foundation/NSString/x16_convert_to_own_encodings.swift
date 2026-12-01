// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x16_convert_to_own_encodings(_ r: Recorder) {
    let a: NSString = "abc"
    let b: NSString = "\u{E9}"
    let c: NSString = "\u{65E5}\u{672C}"
    let d: NSString = "\u{1F600}"
    let e: NSString = ""
    let all = [a, b, c, d, e]
    r.record("smallest", all.map { $0.canBeConverted(to: $0.smallestEncoding) })
    r.record("fastest", all.map { $0.canBeConverted(to: $0.fastestEncoding) })
}
