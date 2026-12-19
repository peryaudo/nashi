// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_webp_suffix(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRkgAAABXRUJQVlA4TDwAAAAvL8AHAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3qGnbCCrJkjySb+bOEf2fgMbCzITGzAA=")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, Data(data.prefix(data.count/2)) as CFData, false)
    CGImageSourceUpdateData(source, Data(data.suffix(data.count-data.count/2)) as CFData, true)
    r.record("type", CGImageSourceGetType(source).map { String(describing: $0) })
    r.record("count", CGImageSourceGetCount(source))
    r.record("status", CGImageSourceGetStatus(source).rawValue)
    r.record("indexStatus", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
}
