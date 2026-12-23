// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_distinct_names(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let config = UIImage.SymbolConfiguration(pointSize: 22)
    for (a, b) in [("gear", "gearshape"), ("trash", "circle"), ("chevron.right", "chevron.forward"), ("doc.on.doc", "document.on.document")] {
        let x = sym(a)
        let y = sym(b)
        let p = sym(a, config)
        let q = sym(b, config)
        r.record(a, ["present": [x != nil, y != nil], "equal": x == y, "identical": x === y,
                     "hashEqual": x?.hash == y?.hash, "configuredEqual": p == q] as [String: Any])
    }
}
