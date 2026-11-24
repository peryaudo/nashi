// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_getObjectValue_for_range(_ r: Recorder) {
    let get: (NumberFormatter) -> (AutoreleasingUnsafeMutablePointer<AnyObject?>?, String, UnsafeMutablePointer<NSRange>?) throws -> Void = NumberFormatter.getObjectValue(_:for:range:)
    _ = get
    r.record("compiled", true)
}
