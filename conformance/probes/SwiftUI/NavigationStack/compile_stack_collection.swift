// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_compile_stack_collection(_ r: Recorder) {
    let reference = {
        let _: NavigationStack<[Int], EmptyView> = NavigationStack(path: Binding.constant([1, 2])) { EmptyView() }
        let _: NavigationStack<NavigationPath, EmptyView> = NavigationStack(path: Binding.constant(NavigationPath())) { EmptyView() }
        let _: NavigationStack<NavigationPath, EmptyView> = NavigationStack { EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
