// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_copy(_ r: Recorder) {
    let first = NavigationPath([1, 2])
    var copy = first
    copy.append("three")
    r.record("counts", [first.count, copy.count])
    r.record("original", first == NavigationPath([1, 2]))
    copy.removeLast()
    r.record("restored", first == copy)
}
