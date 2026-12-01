// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_two_spellings_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", AnyHashable(ns("\u{FC}")) == AnyHashable("u\u{308}"))
}
