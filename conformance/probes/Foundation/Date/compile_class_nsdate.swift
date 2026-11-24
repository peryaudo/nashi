// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_class_nsdate(_ r: Recorder) {
    let type: NSDate.Type = NSDate.self
    _ = type
    let parent: NSObject.Type = NSDate.self
    _ = parent
    r.record("compiled", true)
}
