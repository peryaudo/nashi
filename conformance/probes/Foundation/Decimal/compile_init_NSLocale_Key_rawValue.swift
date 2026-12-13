// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSLocale.Key.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_NSLocale_Key_rawValue(_ r: Recorder) {
    let f: (String) -> NSLocale.Key = NSLocale.Key.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
