// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_mutable_literal_japanese(_ r: Recorder) {
    let x: NSString = "\u{65E5}\u{672C}\u{8A9E}"
    r.record("is_mutable", x is NSMutableString)
}
