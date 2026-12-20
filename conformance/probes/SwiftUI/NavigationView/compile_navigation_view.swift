// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationView_compile_navigation_view(_ r: Recorder) {
    let reference = {
        let view: NavigationView<Text> = NavigationView { Text("A") }
        let _: NavigationView<TupleView<(Text, Color)>> = NavigationView { Text("A"); Color.red }
        let _: any View = view
        @MainActor
        func read<V: View>(_ value: V) -> V.Body { value.body }
        let _: NavigationView<Text>.Body = read(view)
    }
    _ = reference
    r.record("compiles", true)
}
