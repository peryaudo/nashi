// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_setting_file_type = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_setting_file_type(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_setting_file_type(_ r: Recorder) {
    let a = NSTextAttachment(data: png_attachment_setting_file_type, ofType: "public.png")
    let image = UIImage(data: png_attachment_setting_file_type)!
    a.image = image

    r.record("before", a.image === image)
    a.fileType = "public.jpeg"
    r.record("sameImage", a.image === image)
    describe_attachment_setting_file_type(r, "changed", a, png_attachment_setting_file_type)
    let fresh = NSTextAttachment(data: png_attachment_setting_file_type, ofType: "public.png")
    fresh.fileType = "public.jpeg"
    describe_attachment_setting_file_type(r, "freshTyped", fresh, png_attachment_setting_file_type)
}
