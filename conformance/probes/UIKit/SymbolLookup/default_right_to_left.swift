// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_default_right_to_left(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    for name in ["chevron.forward", "chevron.backward", "chevron.right", "arrow.right", "trash"] {
        r.record(name, sym(name)!.flipsForRightToLeftLayoutDirection)
    }
}
