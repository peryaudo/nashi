// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_bounds_negative_values(_ r: Recorder) {
    let a = NSTextAttachment()
    a.bounds = CGRect(x: -3, y: -4.5, width: -10, height: -20)
    r.record("origin", a.bounds.origin)
    r.record("width", a.bounds.size.width)
    r.record("height", a.bounds.size.height)
}
