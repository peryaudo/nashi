// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c10_isEqual_to_two_spellings_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("isEqual", ns("\u{FC}").isEqual(to: "u\u{308}"))
}
