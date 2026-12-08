// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_class_nstimezone(_ r: Recorder) {
    let type: NSTimeZone.Type = NSTimeZone.self
    _ = type
    let parent: NSObject.Type = NSTimeZone.self
    _ = parent
    r.record("compiled", true)
}
