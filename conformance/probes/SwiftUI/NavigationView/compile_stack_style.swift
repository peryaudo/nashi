// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationView_compile_stack_style(_ r: Recorder) {
    let reference = {
        let _: StackNavigationViewStyle = StackNavigationViewStyle.stack
        let _: any NavigationViewStyle = StackNavigationViewStyle()
        let _: any View = NavigationView { EmptyView() }.navigationViewStyle(StackNavigationViewStyle())
        let _: any View = NavigationView { EmptyView() }.navigationViewStyle(.stack)
        let _: any View = NavigationStack { EmptyView() }.navigationViewStyle(StackNavigationViewStyle())
        let _: any View = NavigationStack { EmptyView() }.navigationViewStyle(.stack)
    }
    _ = reference
    r.record("compiles", true)
}
