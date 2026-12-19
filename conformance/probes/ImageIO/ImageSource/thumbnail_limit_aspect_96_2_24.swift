// SPDX-License-Identifier: Apache-2.0
// Pillow Linux, 96 x 2 solid PNG; scaled short side below one.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_thumbnail_limit_aspect_96_2_24(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAGAAAAACCAIAAAAoxk4+AAAAFklEQVR4nGO8pOzGMApwA6aBdsBgBwDMMAE/dzek+wAAAABJRU5ErkJggg==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 24] as CFDictionary)
    r.record("size", image.map { [$0.width, $0.height] })
}
