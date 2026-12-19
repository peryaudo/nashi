// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_getRed(_ r: Recorder) {
    let _: (UIColor, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?, UnsafeMutablePointer<CGFloat>?) -> Bool = { $0.getRed($1, green: $2, blue: $3, alpha: $4) }
    r.record("compiled", true)
}
