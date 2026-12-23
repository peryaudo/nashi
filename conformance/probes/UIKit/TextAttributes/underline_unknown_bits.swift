// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_underline_unknown_bits(_ r: Recorder) {
    for raw in [0x10, 0x10000, 1 << 40, -1] {
        let style = NSUnderlineStyle(rawValue: raw)
        r.record("raw \(raw)", style.rawValue)
        r.record("single \(raw)", style.contains(.single))
        r.record("byWord \(raw)", style.contains(.byWord))
    }
}
