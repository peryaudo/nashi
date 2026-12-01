// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v3_7xyz_intValue_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("intValue", Int(ns("7xyz").intValue))
}
