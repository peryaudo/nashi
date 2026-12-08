// SPDX-License-Identifier: Apache-2.0
// U8: the count of attributes(at: 2) of a plain "abcdef".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u8_plain_count(_ r: Recorder) {
    r.record("count", NSAttributedString(string: "abcdef").attributes(at: 2, effectiveRange: nil).count)
}
