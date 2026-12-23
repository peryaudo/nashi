// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_apply_same_again(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let c = UIImage.SymbolConfiguration(pointSize: 34)
    let image = sym("trash", c)!
    let same = image.applyingSymbolConfiguration(c)!
    r.record("same", [same == image, same === image])
    let none = image.applyingSymbolConfiguration(.unspecified)!
    r.record("unspecified", [none == image, none === image])
}
