// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_style_in_set_and_dictionary(_ r: Recorder) {
    let a = NSMutableParagraphStyle()
    a.lineSpacing = 2
    let b = NSMutableParagraphStyle()
    b.lineSpacing = 2
    let c = NSMutableParagraphStyle()
    c.lineSpacing = 3
    let styles: Set<NSParagraphStyle> = [a, b, c, NSParagraphStyle.default, NSMutableParagraphStyle()]
    r.record("setCount", styles.count)
    let names: [NSParagraphStyle: String] = [a: "two", c: "three"]
    r.record("lookup", names[b.copy() as! NSParagraphStyle])
    r.record("missing", names[NSParagraphStyle.default])
}
