// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_generic_rgb_name_lookup(_ r: Recorder) {
    let color = CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let original = color.colorSpace
    r.record("originalName", original?.name as String?)
    let recreated = original.flatMap { space in space.name.flatMap { CGColorSpace(name: $0) } }
    r.record("accepted", recreated != nil)
    r.record("name", recreated?.name as String?)
    r.record("model", recreated?.model.rawValue)
    r.record("equal", original != nil && recreated == original)
}
