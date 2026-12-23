// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_configured_lookups(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let plain = sym("trash")!
    let compatible = UIImage(systemName: "trash", compatibleWith: nil)!
    r.record("compatibleNil", [plain == compatible, plain === compatible, plain.hash == compatible.hash])
    let small = sym("trash", UIImage.SymbolConfiguration(scale: .small))!
    let large = sym("trash", UIImage.SymbolConfiguration(scale: .large))!
    r.record("scales", [small == large, small == plain, large == plain])
    let unspecified = sym("trash", .unspecified)!
    r.record("unspecified", [unspecified == plain, unspecified === plain])
}
