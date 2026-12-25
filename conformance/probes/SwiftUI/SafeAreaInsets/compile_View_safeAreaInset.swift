// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SafeAreaInsets_compile_View_safeAreaInset(_ r: Recorder) {
    let reference = {
        let _: any View = Color.clear.safeAreaInset(edge: .bottom) { Color.red }
        let _: any View = Color.clear.safeAreaInset(edge: .top, alignment: .leading, spacing: 4) { Color.red }
        let _: any View = Color.clear.safeAreaInset(edge: VerticalEdge.bottom, alignment: HorizontalAlignment.trailing, spacing: nil) { EmptyView() }
        let _: any View = Color.clear.safeAreaInset(edge: .leading) { Color.red }
        let _: any View = Color.clear.safeAreaInset(edge: .trailing, alignment: .bottom, spacing: 4) { Color.red }
        let _: any View = Color.clear.safeAreaInset(edge: HorizontalEdge.leading, alignment: VerticalAlignment.top, spacing: nil) {
            Color.red
            Color.blue
        }
    }
    _ = reference
    r.record("compiles", true)
}
