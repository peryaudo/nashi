// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_sequential_nil_info(_ r: Recorder) {
    var callbacks = CGDataProviderSequentialCallbacks(version: 0, getBytes: { _, _, _ in 0 }, skipForward: { _, _ in 0 }, rewind: { _ in }, releaseInfo: { _ in })
    let provider = CGDataProvider(sequentialInfo: nil, callbacks: &callbacks)
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)
    r.record("bytes", provider?.data.map { Array($0 as Data) })
}
