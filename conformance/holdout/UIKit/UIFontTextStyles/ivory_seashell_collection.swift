// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_ivory_seashell_collection(_ r: Recorder) {
    for size: CGFloat in [11.5, 18.25, 22.5, 45] {
        let font = UIFont.systemFont(ofSize: size, weight: .ultraLight)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
