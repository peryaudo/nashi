// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 36.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_amber_elm_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADQAAAAkCAIAAABJzI4nAAAAYElEQVR4nO3QoRGAMAAEwSQ1YND0QmwUgq5SGAZNMenh5gXitoCfm6/vcZaca27BtRbcijOOMo4yjjKOMo4yjjKOMo6q+/iCc8/dg2u/fs44yjjKOMo4yjjKOMo4yjhqAQGQBTCGLnD6AAAAAElFTkSuQmCC")!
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
