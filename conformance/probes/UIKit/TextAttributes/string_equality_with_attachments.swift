// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_string_equality_with_attachments(_ r: Recorder) {
    let a = NSTextAttachment()
    r.record("shared", NSAttributedString(attachment: a).isEqual(to: NSAttributedString(attachment: a)))
    r.record("distinct", NSAttributedString(attachment: NSTextAttachment())
        .isEqual(to: NSAttributedString(attachment: NSTextAttachment())))
}
