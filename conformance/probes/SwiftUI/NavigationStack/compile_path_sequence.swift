// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_compile_path_sequence(_ r: Recorder) {
    struct Token: Hashable { let id: Int }
    let reference = {
        var path = NavigationPath([Token(id: 3)])
        path = NavigationPath([1, 2])
        let _: Int = path.count
        path.removeLast(0)
        path.removeLast()
    }
    _ = reference
    r.record("compiles", true)
}
