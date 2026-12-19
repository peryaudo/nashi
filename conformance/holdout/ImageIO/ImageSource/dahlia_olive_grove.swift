// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_dahlia_olive_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRlAAAABXRUJQVlA4TEQAAAAvNcAJAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3KIokqblIUoUJTGICaXEF3DOi/xOw4ZqwRQLBPqBHAg==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    r.record("type", CGImageSourceGetType(source).map { String(describing: $0) })
    r.record("count", CGImageSourceGetCount(source))
    r.record("status", CGImageSourceGetStatus(source).rawValue)
    r.record("indexStatus", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
}
