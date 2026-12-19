// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_conforms_NSSecureCoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_: T.Type) {}
    require(CALayer.self)
    r.record("compiled", true)
}
