// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_remove_negative(_ r: Recorder) {
    var path = NavigationPath([1])
    path.removeLast(-1)
    r.record("count", path.count)
}
