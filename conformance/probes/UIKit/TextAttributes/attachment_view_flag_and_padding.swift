// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_view_flag_and_padding = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private final class TextAttributesPaddingProvider: NSObject {}

func probe_UIKit_TextAttributes_attachment_view_flag_and_padding(_ r: Recorder) {
    let a = NSTextAttachment()
    a.allowsTextAttachmentView = false
    r.record("allows", a.allowsTextAttachmentView)
    r.record("uses", a.usesTextAttachmentView)
    a.lineLayoutPadding = 6.5
    r.record("padding", a.lineLayoutPadding)
    a.lineLayoutPadding = -2
    r.record("negativePadding", a.lineLayoutPadding)
    let registered = "dev.nashi.probe.uses-view-public"
    NSTextAttachment.registerViewProviderClass(TextAttributesPaddingProvider.self, forFileType: registered)
    let made: [(String, NSTextAttachment)] = [
        ("image", NSTextAttachment(image: UIImage(data: png_attachment_view_flag_and_padding)!)),
        ("data", NSTextAttachment(data: png_attachment_view_flag_and_padding, ofType: "public.png")),
        ("provider", NSTextAttachment(data: png_attachment_view_flag_and_padding, ofType: registered)),
    ]
    for (name, attachment) in made {
        for allowed in [true, false] {
            attachment.allowsTextAttachmentView = allowed
            r.record("\(name).allows \(allowed)", attachment.allowsTextAttachmentView)
            r.record("\(name).uses \(allowed)", attachment.usesTextAttachmentView)
        }
    }
}
