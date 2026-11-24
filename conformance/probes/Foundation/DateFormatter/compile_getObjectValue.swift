// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_getObjectValue(_ r: Recorder) {
    let method: (DateFormatter) -> (AutoreleasingUnsafeMutablePointer<AnyObject?>?, String, UnsafeMutablePointer<NSRange>?) throws -> Void = DateFormatter.getObjectValue(_:for:range:)
    _ = method
    r.record("compiled", true)
}
