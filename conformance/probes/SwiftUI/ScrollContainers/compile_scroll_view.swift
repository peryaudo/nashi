// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ScrollContainers_compile_scroll_view(_ r: Recorder) {
    let reference = {
        var plain = ScrollView { EmptyView() }
        let _: EmptyView = plain.content
        let _: Axis.Set = plain.axes
        let _: Bool = plain.showsIndicators
        plain.content = EmptyView()
        plain.axes = .horizontal
        plain.showsIndicators = false
        let _ = plain.body
        let _: ScrollView<EmptyView> = ScrollView(.horizontal) { EmptyView() }
        let _: ScrollView<EmptyView> = ScrollView([.horizontal, .vertical], showsIndicators: false) { EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
