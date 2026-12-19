// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_webp_final(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRkgAAABXRUJQVlA4TDwAAAAvL8AHAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3qGnbCCrJkjySb+bOEf2fgMbCzITGzAA=")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
