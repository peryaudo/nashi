// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_hazel_compass_fresh_stakes(_ r: Recorder) {
    let t = NSTextTab(textAlignment: .justified, location: 512.75)
    r.record("alignment", t.alignment.rawValue)
    r.record("location", t.location)
    r.record("optionCount", t.options.count)
    let u = NSTextTab(textAlignment: .natural, location: 512.75)
    r.record("u.alignment", u.alignment.rawValue)
    r.record("equal", t == u)
    let v = t.copy() as! NSTextTab
    r.record("copyEqual", v.isEqual(t))
}
