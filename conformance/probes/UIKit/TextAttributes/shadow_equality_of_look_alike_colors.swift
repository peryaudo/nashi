// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_equality_of_look_alike_colors(_ r: Recorder) {
    func shadow(_ color: UIColor) -> NSShadow {
        let value = NSShadow()
        value.shadowColor = color
        return value
    }
    let rgbBlack = UIColor(red: 0, green: 0, blue: 0, alpha: 1)
    let grayBlack = UIColor(white: 0, alpha: 1)
    r.record("rgbAgainstGray", shadow(rgbBlack) == shadow(grayBlack))
    r.record("distinctObjects", shadow(rgbBlack) == shadow(UIColor(red: 0, green: 0, blue: 0, alpha: 1)))
    let third = UIColor(white: 0, alpha: 1.0 / 3.0)
    r.record("grayThirdAgainstDefault", shadow(third) == NSShadow())
    let rgbThird = UIColor(red: 0, green: 0, blue: 0, alpha: 1.0 / 3.0)
    r.record("rgbThirdAgainstDefault", shadow(rgbThird) == NSShadow())
}
