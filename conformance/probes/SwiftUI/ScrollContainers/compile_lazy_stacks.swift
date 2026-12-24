// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func requireSet<T: Equatable & OptionSet & Sendable>(_: T.Type) {}
private func requireBody<T: View>(_: T.Type) where T.Body == Never {}

@MainActor
func probe_SwiftUI_ScrollContainers_compile_lazy_stacks(_ r: Recorder) {
    requireSet(PinnedScrollableViews.self)
    requireBody(LazyVStack<EmptyView>.self)
    requireBody(LazyHStack<EmptyView>.self)
    let reference = {
        let _: UInt32 = PinnedScrollableViews.sectionHeaders.rawValue
        let _: PinnedScrollableViews = PinnedScrollableViews(rawValue: UInt32(1))
        let _: PinnedScrollableViews = [.sectionHeaders, .sectionFooters]
        let _: LazyVStack<EmptyView> = LazyVStack { EmptyView() }
        let _: LazyVStack<EmptyView> = LazyVStack(alignment: .leading, spacing: 4, pinnedViews: [.sectionHeaders]) { EmptyView() }
        let _: LazyHStack<EmptyView> = LazyHStack { EmptyView() }
        let _: LazyHStack<EmptyView> = LazyHStack(alignment: .top, spacing: nil, pinnedViews: .sectionFooters) { EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
