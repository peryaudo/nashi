// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let bytes_cobalt_sparrow_loaded_parcel = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAUAAAAECAYAAABGM/VAAAAAEUlEQVR42mNgYPj/HxNTJAgAYkYn2ZXCaNYAAAAASUVORK5CYII=")!

func probe_UIKit_TextAttributes_cobalt_sparrow_loaded_parcel(_ r: Recorder) {
    let a = NSTextAttachment(data: bytes_cobalt_sparrow_loaded_parcel, ofType: "public.png")
    r.record("image", a.image?.size)
    r.record("contents", a.contents == bytes_cobalt_sparrow_loaded_parcel)
    r.record("fileType", a.fileType)
    r.record("bounds", a.bounds)
}
