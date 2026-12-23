// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_juniper_coast_lantern(_ r: Recorder) {
    let font = UIFont.systemFont(ofSize: 21)
    for (key, string) in [("halfwidth", "ｶｷｸｹｺ"), ("punctuation", "『・？』"), ("fullwidth", "ＸＹＺ１２３")] {
        let size = (string as NSString).size(withAttributes: [.font: font])
        let width = Double(size.width)
        let height = Double(size.height)
        r.record(key + ".measure", text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
    }
}
