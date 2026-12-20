// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_amethyst_mosaic_tiles(_ r: Recorder) {
    let center: CGFloat = 18.0
    for offset in [-15, -7, -1, 1, 7, 15] {
        let size = center + CGFloat(offset) / 64
        let font = UIFont.systemFont(ofSize: size, weight: .ultraLight)
        r.record(String(Double(size)), [Double(font.xHeight), Double(font.xHeight / font.pointSize * 2048)])
    }
}
