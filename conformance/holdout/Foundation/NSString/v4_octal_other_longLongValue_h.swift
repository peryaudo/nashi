// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v4_octal_other_longLongValue_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("longLongValue", String(ns("0o7").longLongValue))
}
