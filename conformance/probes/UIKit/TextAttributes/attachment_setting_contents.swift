// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_setting_contents = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_setting_contents(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_setting_contents(_ r: Recorder) {
    let a = NSTextAttachment(data: png_attachment_setting_contents, ofType: "public.png")
    let image = UIImage(data: png_attachment_setting_contents)!
    a.image = image

    r.record("before", a.image === image)
    let bytes = Data([9, 8, 7])
    a.contents = bytes
    r.record("sameImage", a.image === image)
    describe_attachment_setting_contents(r, "replaced", a, bytes)
    a.contents = nil
    describe_attachment_setting_contents(r, "cleared", a, bytes)
}
