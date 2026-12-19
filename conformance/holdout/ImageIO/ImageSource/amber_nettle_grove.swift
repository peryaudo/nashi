// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 38.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_amber_nettle_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADQAAAAmCAIAAAAEBC8sAAAAZElEQVR4nO3QoRGAMBQEUUINGDS9EIuKSFcUhkFTDD3snPhiXwE3O9fe41xyxr0F19bgVpxxlHGUcZRxlHGUcZRxlHFU6bi2X19w7pk9uFb6OeMo4yjjKOMo4yjjKOMo46jScT+7MAU0gX7q/wAAAABJRU5ErkJggg==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
