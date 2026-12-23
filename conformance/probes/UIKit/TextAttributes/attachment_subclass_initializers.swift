// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TextAttributesAttachmentSubclass: NSTextAttachment {
    var tag = 3
}

func probe_UIKit_TextAttributes_attachment_subclass_initializers(_ r: Recorder) {
    let a = TextAttributesAttachmentSubclass()
    r.record("plainTag", a.tag)
    r.record("plainImage", a.image == nil)
    let b = TextAttributesAttachmentSubclass(data: nil, ofType: nil)
    r.record("dataTag", b.tag)
    r.record("dataContents", b.contents == nil)
    r.record("character", TextAttributesAttachmentSubclass.character == NSTextAttachment.character)
}
