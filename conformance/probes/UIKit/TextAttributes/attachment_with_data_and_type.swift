// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_with_data_and_type = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!
private func describe_attachment_with_data_and_type(_ r: Recorder, _ key: String, _ a: NSTextAttachment, _ data: Data) {
    let image = a.image
    r.record("\(key).image", image?.size)
    r.record("\(key).contents", a.contents?.count)
    r.record("\(key).sameBytes", a.contents == data)
    r.record("\(key).fileType", a.fileType)
    r.record("\(key).hasWrapper", a.fileWrapper != nil)
}

func probe_UIKit_TextAttributes_attachment_with_data_and_type(_ r: Recorder) {
    let a = NSTextAttachment(data: png_attachment_with_data_and_type, ofType: "public.png")
    r.record("bounds", a.bounds)
    describe_attachment_with_data_and_type(r, "made", a, png_attachment_with_data_and_type)
    let firstRead = a.fileWrapper
    let secondRead = a.fileWrapper
    r.record("sameWrapperTwice", firstRead === secondRead)
    a.fileWrapper = nil
    describe_attachment_with_data_and_type(r, "unwrapped", a, png_attachment_with_data_and_type)
}
