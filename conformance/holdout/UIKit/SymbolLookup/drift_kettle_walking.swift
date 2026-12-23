// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_drift_kettle_walking(_ r: Recorder) {
    let names = ["PENCIL", "Star", " lock", "folder ", "Calendar", "", "camera\t"]
    for (i, name) in names.enumerated() {
        r.record(String(i), [UIImage(systemName: name) == nil, UIImage(systemName: name, compatibleWith: nil) == nil,
                             UIImage(systemName: name, withConfiguration: nil) == nil])
    }
}
