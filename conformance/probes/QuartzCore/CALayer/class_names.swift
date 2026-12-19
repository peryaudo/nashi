// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_class_names(_ r: Recorder) {
    r.record("reflected", String(reflecting: CALayer.self))
    r.record("objc", NSStringFromClass(CALayer.self))
}
