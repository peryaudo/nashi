// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_amber_spruce_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADgAAAAoCAIAAAAkMq7SAAAAZElEQVR4nO3QoRGDAAAEQaAGDJpegkUh6IrCYtAUkyYWkZnbAn5ufrzXz6Ad18w3J774kkK1QrVCtUK1QrVCtUK1QrVCtXHZHz76PTe++TePFqoVqhWqFaoVqhWqFaoVqhWq/QBkugU4DWZrVgAAAABJRU5ErkJggg==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
