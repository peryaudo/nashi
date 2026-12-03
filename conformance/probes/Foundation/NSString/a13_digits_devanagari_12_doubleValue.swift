// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a13_digits_devanagari_12_doubleValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("doubleValue", String(ns("\u{967}\u{968}").doubleValue))
}
