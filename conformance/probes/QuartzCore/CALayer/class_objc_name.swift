// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_class_objc_name(_ r: Recorder) {
    r.record("objc", NSStringFromClass(CALayer.self))
}
