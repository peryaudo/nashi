// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_birch_elm_lantern(_ r: Recorder) {
    let literal = CGColorSpace.extendedLinearGray
    r.record("literal", literal as String)
    let space = CGColorSpace(name: literal)
    r.record("name", space?.name as String?)
    r.record("model", space?.model.rawValue)
    r.record("count", space?.numberOfComponents)
}
