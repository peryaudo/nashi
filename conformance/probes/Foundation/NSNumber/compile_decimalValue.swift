// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_decimalValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, Decimal> = \NSNumber.decimalValue
    _ = path
    r.record("compiled", true)
}
