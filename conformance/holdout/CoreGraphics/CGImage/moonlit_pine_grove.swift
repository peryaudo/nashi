// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_moonlit_pine_grove(_ r: Recorder) {
    let provider = CGDataProvider(data: Data([7, 23, 61, 92, 103]) as CFData)
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)
    r.record("first", provider?.data.map { Array($0 as Data) })
    r.record("second", provider?.data.map { Array($0 as Data) })
}
