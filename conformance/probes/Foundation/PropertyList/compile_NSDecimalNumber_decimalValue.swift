// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDecimalNumber.decimalValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_NSDecimalNumber_decimalValue(_ r: Recorder) {
    let k: KeyPath<NSDecimalNumber, Decimal> = \.decimalValue
    _ = k
    r.record("compiled", true)
}
