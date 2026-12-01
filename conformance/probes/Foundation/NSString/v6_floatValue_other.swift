// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v6_floatValue_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("values", ["1e40", "0.3", "16777219", "-1e39"].map { String(ns($0).floatValue) })
}
