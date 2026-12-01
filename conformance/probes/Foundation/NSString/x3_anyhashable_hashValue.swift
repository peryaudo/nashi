// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_hashValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", AnyHashable(ns("abc")).hashValue == AnyHashable("abc").hashValue)
}
