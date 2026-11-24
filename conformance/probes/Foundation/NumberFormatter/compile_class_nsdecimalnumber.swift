// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_class_nsdecimalnumber(_ r: Recorder) {
    let type: NSDecimalNumber.Type = NSDecimalNumber.self
    _ = type
    let parent: NSNumber.Type = NSDecimalNumber.self
    _ = parent
    r.record("compiled", true)
}
