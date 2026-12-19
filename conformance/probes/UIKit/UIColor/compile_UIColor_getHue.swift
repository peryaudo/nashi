// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_getHue(_ r: Recorder) {
    let _: (UIColor, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?) -> Bool = { $0.getHue($1, saturation: $2, brightness: $3, alpha: $4) }
    r.record("compiled", true)
}
