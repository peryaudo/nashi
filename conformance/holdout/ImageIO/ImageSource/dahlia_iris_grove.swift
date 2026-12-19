// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 36.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_dahlia_iris_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRlAAAABXRUJQVlA4TEQAAAAvNcAIAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3KIokqblIUoUJTGICaXH/943o/wRsuCZs0SLYB/RoAQ==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
