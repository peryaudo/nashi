// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_nil_data_values(_ r: Recorder) {
    let a = NSTextAttachment(data: nil, ofType: nil)
    r.record("image", a.image == nil)
    r.record("contents", a.contents == nil)
    r.record("fileType", a.fileType)
    r.record("fileWrapper", a.fileWrapper == nil)
    r.record("bounds", a.bounds)
    r.record("allowsView", a.allowsTextAttachmentView)
    r.record("usesView", a.usesTextAttachmentView)
    r.record("padding", a.lineLayoutPadding)
}
