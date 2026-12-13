// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSLocale.Key.decimalSeparator.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_static_NSLocale_Key_decimalSeparator(_ r: Recorder) {
    let value: NSLocale.Key = NSLocale.Key.decimalSeparator
    _ = value
    r.record("compiled", true)
}
