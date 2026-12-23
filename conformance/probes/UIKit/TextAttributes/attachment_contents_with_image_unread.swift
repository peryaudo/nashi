// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_contents_with_image_unread = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_contents_with_image_unread(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_contents_with_image_unread(_ r: Recorder) {
    let a = NSTextAttachment(data: nil, ofType: nil)
    a.fileType = "public.png"
    a.contents = png_attachment_contents_with_image_unread
    describe_attachment_contents_with_image_unread(r, "loaded", a, png_attachment_contents_with_image_unread)
    let image = UIImage(data: png_attachment_contents_with_image_unread)!
    a.image = image
    a.contents = Data([0])
    describe_attachment_contents_with_image_unread(r, "unread", a, png_attachment_contents_with_image_unread)
}
