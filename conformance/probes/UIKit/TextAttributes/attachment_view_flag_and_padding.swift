// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_view_flag_and_padding(_ r: Recorder) {
    let a = NSTextAttachment()
    a.allowsTextAttachmentView = false
    r.record("allows", a.allowsTextAttachmentView)
    r.record("uses", a.usesTextAttachmentView)
    a.lineLayoutPadding = 6.5
    r.record("padding", a.lineLayoutPadding)
    a.lineLayoutPadding = -2
    r.record("negativePadding", a.lineLayoutPadding)
}
