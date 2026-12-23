// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_setting_file_wrapper = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_setting_file_wrapper(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_setting_file_wrapper(_ r: Recorder) {
    let a = NSTextAttachment(data: png_attachment_setting_file_wrapper, ofType: "public.png")
    let image = UIImage(data: png_attachment_setting_file_wrapper)!
    a.image = image

    let bytes = Data([4, 4])
    let wrapper = FileWrapper(regularFileWithContents: bytes)
    wrapper.preferredFilename = "note.txt"
    a.fileWrapper = wrapper
    r.record("sameWrapper", a.fileWrapper === wrapper)
    r.record("sameImage", a.image === image)
    describe_attachment_setting_file_wrapper(r, "replaced", a, bytes)
}
