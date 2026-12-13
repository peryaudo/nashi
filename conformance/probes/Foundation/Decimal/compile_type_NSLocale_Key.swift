// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for NSLocale.Key.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_type_NSLocale_Key(_ r: Recorder) {
    let value: NSLocale.Key? = nil
    _ = value
    r.record("compiled", true)
}
