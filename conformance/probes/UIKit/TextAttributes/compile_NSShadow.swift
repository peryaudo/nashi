// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSShadow(_ r: Recorder) {
    let shadow: NSShadow = NSShadow()
    let fromCoder: (NSCoder) -> NSShadow? = NSShadow.init(coder:)
    shadow.shadowOffset = CGSize(width: 1, height: 1)
    let offset: CGSize = shadow.shadowOffset
    shadow.shadowBlurRadius = 1
    let blur: CGFloat = shadow.shadowBlurRadius
    shadow.shadowColor = UIColor.red
    let color: Any? = shadow.shadowColor
    _ = (fromCoder, offset, blur, color)
    r.record("compiled", true)
}
