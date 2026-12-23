// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lookup_case_and_space_variants(_ r: Recorder) {
    let names = ["XMARK", "Xmark", "chevron.Right", " trash", " circle ", "plus\n", "Gear"]
    for (i, name) in names.enumerated() {
        r.record(String(i), UIImage(systemName: name) == nil)
    }
}
