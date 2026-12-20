// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_equality(_ r: Recorder) {
    func erased<T: Hashable>(_ value: T) -> NavigationPath {
        var path = NavigationPath()
        path.append(value)
        return path
    }
    var appended = NavigationPath()
    appended.append(1)
    appended.append(2)
    r.record("equal", [NavigationPath() == NavigationPath(), NavigationPath([1, 2]) == NavigationPath([1, 2]), NavigationPath([1, 2]) == NavigationPath([2, 1]), NavigationPath([1]) == NavigationPath([Int64(1)]), appended == NavigationPath([1, 2]), erased(1) == NavigationPath([1])])
}
