// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_ivory_walnut_foreign_tint(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowColor = 42
    r.record("isNil", shadow.shadowColor == nil)
    r.record("number", shadow.shadowColor as? Int)
    r.record("isUIColor", shadow.shadowColor.map { $0 is UIColor })
}
