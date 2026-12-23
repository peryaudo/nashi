// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_tawny_lagoon_hollow_vessel(_ r: Recorder) {
    let a = NSTextAttachment(data: Data(), ofType: nil)
    r.record("image", a.image == nil)
    r.record("contents", a.contents?.count)
    r.record("fileType", a.fileType)
    r.record("bounds", a.bounds)
    r.record("allowsView", a.allowsTextAttachmentView)
    r.record("padding", a.lineLayoutPadding)
}
