// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 38.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_amber_juniper_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADgAAAAmCAIAAAAeOM+iAAAAZklEQVR4nO3QsRGAIBQEUT41mBDTi6ZGBnRlYSTEFmMTS/Bn9hVws3Ox+lloz3vgmxVf3MRQmqE0Q2mG0gylGUozlGYoLU1otPvDR+e48M00jxpKM5RmKM1QmqE0Q2mG0gylpQn9AUlTBTSF/3JMAAAAAElFTkSuQmCC")!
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
