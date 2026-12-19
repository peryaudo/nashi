// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_values_CGImageByteOrderInfo(_ r: Recorder) {
    let values: [CGImageByteOrderInfo] = [.orderMask, .orderDefault, .order16Little, .order32Little, .order16Big, .order32Big]
    r.record("raw", values.map { $0.rawValue })
    r.record("debug", values.map { $0.debugDescription })
    r.record("all", CGImageByteOrderInfo.allCases.map { $0.rawValue })
    r.record("unknown", CGImageByteOrderInfo(rawValue: 123456)?.rawValue)
}
