// SPDX-License-Identifier: Apache-2.0
// U9: whether a CGPath and a CGMutablePath share an identifier.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_type_id_path_and_mutable_path(_ r: Recorder) {
    let rect = CGRect(x: 1, y: 2, width: 30, height: 40)
    let path = CGPath(rect: rect, transform: nil) as CFTypeRef
    let mutable = CGMutablePath() as CFTypeRef
    r.record("path_and_mutable", CFGetTypeID(path) == CFGetTypeID(mutable))
    r.record("path_and_data", CFGetTypeID(path) == CFDataGetTypeID())
}
