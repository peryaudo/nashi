// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_getObjectValue(_ r: Recorder) {
    let method: (DateComponentsFormatter) -> (AutoreleasingUnsafeMutablePointer<AnyObject?>?, String, AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool = DateComponentsFormatter.getObjectValue(_:for:errorDescription:)
    _ = method
    r.record("compiled", true)
}
