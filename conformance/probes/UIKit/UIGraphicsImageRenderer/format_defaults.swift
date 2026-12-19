// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_format_defaults(_ r: Recorder) {
    func values(_ f: UIGraphicsImageRendererFormat) -> [String: Any] {
        ["scale": f.scale, "opaque": f.opaque, "range": f.preferredRange.rawValue,
         "extended": f.prefersExtendedRange, "hdr": f.supportsHighDynamicRange, "bounds": f.bounds]
    }
    let a = UIGraphicsImageRendererFormat.default()
    let b = UIGraphicsImageRendererFormat.preferred()
    let c = UIGraphicsImageRendererFormat()
    r.record("default", values(a))
    r.record("preferred", values(b))
    r.record("init", values(c))
    r.record("identity", [a === UIGraphicsImageRendererFormat.default(), b === UIGraphicsImageRendererFormat.preferred(), c === UIGraphicsImageRendererFormat()])
}
