// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_NSDecimalNumber_multiplying(_ r: Recorder) {
    let method: (NSDecimalNumber) -> (NSDecimalNumber) -> NSDecimalNumber = NSDecimalNumber.multiplying(by:)
    _ = method
    r.record("compiled", true)
}
