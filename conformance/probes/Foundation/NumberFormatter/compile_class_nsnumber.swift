// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_class_nsnumber(_ r: Recorder) {
    let type: NSNumber.Type = NSNumber.self
    _ = type
    let parent: NSValue.Type = NSNumber.self
    _ = parent
    r.record("compiled", true)
}
