// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_class_Formatter(_ r: Recorder) {
    let type: Formatter.Type = Formatter.self
    _ = type
    let parent: NSObject.Type = Formatter.self
    _ = parent
    r.record("compiled", true)
}
