// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_empty(_ r: Recorder) {
    let provider = CGDataProvider(data: Data([]) as CFData)
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)
    r.record("first", provider?.data.map { Array($0 as Data) })
    r.record("second", provider?.data.map { Array($0 as Data) })
}
