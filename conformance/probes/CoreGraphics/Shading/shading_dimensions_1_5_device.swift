// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_shading_dimensions_1_5_device(_ r: Recorder) {
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        let t = input[0]
        output[0] = 0.15 + 0.7 * t
        output[1] = 0.35 + 0.3 * t
        output[2] = 0.8 - 0.6 * t
        output[3] = 1
    }, releaseInfo: nil)
    let candidate = CGFunction(info: nil, domainDimension: 1, domain: nil, rangeDimension: 5, range: nil, callbacks: &callbacks)
    guard let function = candidate else { r.record("functionCreated", false); return }
    let space = CGColorSpaceCreateDeviceRGB()
    let shading = CGShading(axialSpace: space, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false)
    r.record("created", shading != nil)
}
