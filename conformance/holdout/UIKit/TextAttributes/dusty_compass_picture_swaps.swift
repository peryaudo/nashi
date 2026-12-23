// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let bytes_dusty_compass_picture_swaps = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAUAAAAECAYAAABGM/VAAAAAEUlEQVR42mNgYPj/HxNTJAgAYkYn2ZXCaNYAAAAASUVORK5CYII=")!

func probe_UIKit_TextAttributes_dusty_compass_picture_swaps(_ r: Recorder) {
    let image = UIImage(data: bytes_dusty_compass_picture_swaps)!
    let a = NSTextAttachment(image: image)
    r.record("sameInstance", a.image === image)
    r.record("startContents", a.contents == nil)
    r.record("startType", a.fileType)
    a.contents = Data([7, 7, 7])
    r.record("afterContents", a.image?.size)
    a.image = image
    r.record("contentsAfterImage", a.contents?.count)
    a.fileType = "public.tiff"
    r.record("imageAfterType", a.image?.size)
    r.record("contentsAfterType", a.contents?.count)
}
