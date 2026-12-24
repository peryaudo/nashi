// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func requireEquatable<T: Equatable>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ScrollContainers_compile_reader_indicators_and_footers(_ r: Recorder) {
    requireEquatable(ScrollIndicatorVisibility.self)
    let kinds: [ScrollIndicatorVisibility] = [.automatic, .visible, .hidden, .never]
    r.record("equality", kinds.map { a in kinds.map { b in a == b } })
    let reference = {
        let reader = ScrollViewReader { (proxy: ScrollViewProxy) -> EmptyView in
            let later = {
                proxy.scrollTo(1)
                proxy.scrollTo("name", anchor: .top)
                proxy.scrollTo(2, anchor: nil)
            }
            _ = later
            return EmptyView()
        }
        let _: (ScrollViewProxy) -> EmptyView = reader.content
        let _: any View = reader
        let values: [ScrollIndicatorVisibility] = [.automatic, .visible, .hidden, .never]
        let _: any View = EmptyView().scrollIndicators(values[0])
        let _: any View = EmptyView().scrollIndicators(.never, axes: .horizontal)
        let _: any View = EmptyView().scrollIndicators(.hidden, axes: [.vertical, .horizontal])
        let _: any View = LazyVStack { Section(content: { EmptyView() }, footer: { Color.clear }) }
        let _: any View = LazyVStack { Section { EmptyView() } header: { Color.clear } footer: { Color.clear } }
    }
    _ = reference
    r.record("compiles", true)
}
