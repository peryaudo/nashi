// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSLocale.Key.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_property_NSLocale_Key_rawValue(_ r: Recorder) {
    let f: (NSLocale.Key) -> String = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
