// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_default_identity(_ r: Recorder) {
    let a = NSParagraphStyle.default
    let b = NSParagraphStyle.default
    r.record("sameObject", a === b)
    r.record("isMutableClass", a is NSMutableParagraphStyle)
    r.record("isExactClass", type(of: a) == NSParagraphStyle.self)
    let m = a.mutableCopy() as! NSMutableParagraphStyle
    m.headIndent = 21
    r.record("defaultAfterEditingCopy", NSParagraphStyle.default.headIndent)
}
