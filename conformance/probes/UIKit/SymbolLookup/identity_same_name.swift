// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_identity_same_name(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let a = sym("trash")!
    let b = sym("trash")!
    r.record("identical", a === b)
    r.record("equal", a == b)
    r.record("hashEqual", a.hash == b.hash)
    let c = sym("trash", UIImage.SymbolConfiguration(pointSize: 22))!
    let d = sym("trash", UIImage.SymbolConfiguration(pointSize: 22))!
    r.record("configuredIdentical", c === d)
    r.record("configuredEqual", c == d)
    r.record("configuredHashEqual", c.hash == d.hash)
}
