// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_bounds_null_and_nan(_ r: Recorder) {
    let a = NSTextAttachment()
    a.bounds = .null
    r.record("isNull", a.bounds.isNull)
    r.record("nullOrigin", a.bounds.origin)
    r.record("nullSize", a.bounds.size)
    a.bounds = CGRect(x: CGFloat.nan, y: 1, width: CGFloat.infinity, height: 2)
    r.record("origin", a.bounds.origin)
    r.record("size", a.bounds.size)
}
