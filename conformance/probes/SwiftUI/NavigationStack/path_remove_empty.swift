// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_remove_empty(_ r: Recorder) {
    var path = NavigationPath()
    path.removeLast()
    r.record("count", path.count)
}
