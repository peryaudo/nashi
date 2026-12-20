// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_initial_counts(_ r: Recorder) {
    let paths = [NavigationPath(), NavigationPath([Int]()), NavigationPath([1, 2, 3])]
    r.record("count", paths.map { $0.count })
    r.record("empty", paths.map { $0.isEmpty })
}
