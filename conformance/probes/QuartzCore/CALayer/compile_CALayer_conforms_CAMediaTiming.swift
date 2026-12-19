// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_conforms_CAMediaTiming(_ r: Recorder) {
    func require<T: CAMediaTiming>(_: T.Type) {}
    require(CALayer.self)
    r.record("compiled", true)
}
