// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_amber_grove_lantern(_ r: Recorder) {
    let literal = CGColorSpace.itur_2020
    r.record("literal", literal as String)
    let space = CGColorSpace(name: literal)
    r.record("name", space?.name as String?)
    r.record("model", space?.model.rawValue)
    r.record("count", space?.numberOfComponents)
}
