// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_silver_badger_blank_tint(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowColor = UIColor.orange
    shadow.shadowColor = nil
    r.record("isNil", shadow.shadowColor == nil)
    r.record("equalsFresh", shadow == NSShadow())
}
