// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_values_CGImageAlphaInfo(_ r: Recorder) {
    let values: [CGImageAlphaInfo] = [.none, .premultipliedLast, .premultipliedFirst, .last, .first, .noneSkipLast, .noneSkipFirst, .alphaOnly]
    r.record("raw", values.map { $0.rawValue })
    r.record("debug", values.map { $0.debugDescription })
    r.record("all", CGImageAlphaInfo.allCases.map { $0.rawValue })
    r.record("unknown", CGImageAlphaInfo(rawValue: 123456)?.rawValue)
}
