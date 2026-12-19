// SPDX-License-Identifier: Apache-2.0
// Pillow Linux, 2 x 96 solid PNG; scaled short side below one.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_thumbnail_limit_aspect_2_96_24(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAIAAABgCAIAAAC46DQiAAAAGUlEQVR4nGO8pOzGwMDAxMDAMEqNUoOOAgA30gH7kol9qAAAAABJRU5ErkJggg==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 24] as CFDictionary)
    r.record("size", image.map { [$0.width, $0.height] })
}
