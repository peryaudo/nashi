// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsHeadroom(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (CALayer) -> CGFloat = { $0.contentsHeadroom }
        let _: (CALayer, CGFloat) -> Void = { $0.contentsHeadroom = $1 }
    }
    r.record("compiled", true)
}
