// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_nsmeasurement(_ r: Recorder) {
    let type: NSMeasurement.Type = NSMeasurement.self
    _ = type
    let parent: NSObject.Type = NSMeasurement.self
    _ = parent
    r.record("compiled", true)
}
