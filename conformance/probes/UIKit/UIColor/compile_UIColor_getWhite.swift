// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_getWhite(_ r: Recorder) {
    let _: (UIColor, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?) -> Bool = { $0.getWhite($1, alpha: $2) }
    r.record("compiled", true)
}
