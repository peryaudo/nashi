// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 42.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_amber_thyme_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADQAAAAqCAIAAABzxu9XAAAAaElEQVR4nO3QoRGAMBQEUUINGDS9EIuKSFcUhkFTDD3snPhiXwE3O9fe41xyxr0F19bgVpxxlHGUcZRxlHGUcZRxlHGUcVTpuLZfX3DumT24Vvo54yjjKOMo4yjjKOMo4yjjKOOo0nE/PUYFPFo60lEAAAAASUVORK5CYII=")!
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
