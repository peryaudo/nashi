// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_NSDecimalNumber_dividing(_ r: Recorder) {
    let method: (NSDecimalNumber) -> (NSDecimalNumber) -> NSDecimalNumber = NSDecimalNumber.dividing(by:)
    _ = method
    r.record("compiled", true)
}
