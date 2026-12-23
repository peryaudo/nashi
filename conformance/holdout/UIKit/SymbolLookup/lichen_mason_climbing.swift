// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lichen_mason_climbing(_ r: Recorder) {
    for name in ["calendar", "link"] {
        let first = UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(weight: .medium))!
        let second = UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(weight: .medium))!
        r.record(name, [first === second, first == second, first.hash == second.hash, first.isSymbolImage])
    }
    r.record("different", UIImage(systemName: "star") == UIImage(systemName: "lock"))
}
