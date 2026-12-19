// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_convertTime_to(_ r: Recorder) {
    let _: (CALayer, CFTimeInterval, CALayer?) -> CFTimeInterval = { $0.convertTime($1, to: $2) }
    r.record("compiled", true)
}
