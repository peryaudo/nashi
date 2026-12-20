// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_data_slice(_ r: Recorder) {
    let buffer = Data((0..<56).map { UInt8($0) })
    let slice = buffer[10..<46]
    r.record("inputStartIndex", slice.startIndex)
    let provider = CGDataProvider(data: slice as CFData)
    let returned = provider?.data.map { $0 as Data }
    r.record("startIndex", returned?.startIndex)
    r.record("count", returned?.count)
    r.record("bytes", returned.map { Array($0) })
}
