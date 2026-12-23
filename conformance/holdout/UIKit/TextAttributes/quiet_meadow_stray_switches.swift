// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_quiet_meadow_stray_switches(_ r: Recorder) {
    for raw in [0x20, 0x8007, 0x7FFFFFFF, -2] {
        let style = NSUnderlineStyle(rawValue: raw)
        r.record("raw \(raw)", style.rawValue)
        r.record("double \(raw)", style.contains(.double))
    }
}
