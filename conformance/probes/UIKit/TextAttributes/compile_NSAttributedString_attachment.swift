// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSAttributedString_attachment(_ r: Recorder) {
    let a = NSTextAttachment()
    let first: NSAttributedString = NSAttributedString(attachment: a)
    let second = NSAttributedString(attachment: a, attributes: [.kern: 1.0])
    let third = NSMutableAttributedString(attachment: a)
    _ = (first, second, third)
    r.record("compiled", true)
}
