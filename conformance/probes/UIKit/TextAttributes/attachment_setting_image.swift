// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_setting_image = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_setting_image(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_setting_image(_ r: Recorder) {
    let a = NSTextAttachment(data: png_attachment_setting_image, ofType: "public.png")
    let image = UIImage(data: png_attachment_setting_image)!
    a.image = image

    let other = UIImage(data: png_attachment_setting_image)!
    a.image = other
    r.record("sameImage", a.image === other)
    describe_attachment_setting_image(r, "replaced", a, png_attachment_setting_image)
    a.image = nil
    describe_attachment_setting_image(r, "cleared", a, png_attachment_setting_image)
    let fresh = NSTextAttachment(data: png_attachment_setting_image, ofType: "public.png")
    fresh.image = nil
    describe_attachment_setting_image(r, "freshUnimaged", fresh, png_attachment_setting_image)
}
