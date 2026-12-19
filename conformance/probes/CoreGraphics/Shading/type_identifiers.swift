// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_type_identifiers(_ r: Recorder) {
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        let t = input[0]
        output[0] = 0.15 + 0.7 * t
        output[1] = 0.35 + 0.3 * t
        output[2] = 0.8 - 0.6 * t
        output[3] = 1
    }, releaseInfo: nil)
    let candidate = CGFunction(info: nil, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: [0, 1, 0, 1, 0, 1, 0, 1], callbacks: &callbacks)
    guard let function = candidate else { return }
    let space = CGColorSpaceCreateDeviceRGB()
    let shading = CGShading(axialSpace: space, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false)
    guard let shading else { return }
    r.record("functionType", CGFunction.typeID == CFGetTypeID(function))
    r.record("shadingType", CGShading.typeID == CFGetTypeID(shading))
    r.record("distinct", CGFunction.typeID != CGShading.typeID)
}
