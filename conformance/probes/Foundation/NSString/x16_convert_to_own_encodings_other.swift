// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x16_convert_to_own_encodings_other(_ r: Recorder) {
    let a: NSString = "xyz!"
    let b: NSString = "\u{FC}"
    let c: NSString = "\u{20AC}"
    let d: NSString = "\u{1F44D}"
    let e: NSString = ""
    let all = [a, b, c, d, e]
    r.record("smallest", all.map { $0.canBeConverted(to: $0.smallestEncoding) })
    r.record("fastest", all.map { $0.canBeConverted(to: $0.fastestEncoding) })
}
