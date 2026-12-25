// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireValue<T: Equatable & Sendable>(_: T.Type) {}
private func requireBody<T: View>(_: T.Type) where T.Body == Never {}

@MainActor
func probe_SwiftUI_LazyGrids_compile_grid_declarations(_ r: Recorder) {
    requireValue(GridItem.self)
    requireValue(GridItem.Size.self)
    requireBody(LazyVGrid<EmptyView>.self)
    requireBody(LazyHGrid<EmptyView>.self)
    let reference = {
        let _: GridItem.Size = .fixed(10)
        let _: GridItem.Size = .flexible()
        let _: GridItem.Size = .flexible(minimum: 20)
        let _: GridItem.Size = .flexible(maximum: 20)
        let _: GridItem.Size = .adaptive(minimum: 20)
        let _: GridItem.Size = .adaptive(minimum: 20, maximum: 40)
        var item = GridItem()
        item.size = .fixed(4)
        item.spacing = 3
        item.alignment = .topLeading
        let _: CGFloat? = item.spacing
        let _: Alignment? = item.alignment
        let _: GridItem = GridItem(.fixed(4), spacing: 2, alignment: .bottom)
        let _: LazyVGrid<EmptyView> = LazyVGrid(columns: [item]) { EmptyView() }
        let _: LazyVGrid<EmptyView> = LazyVGrid(columns: [item], alignment: .leading, spacing: nil, pinnedViews: [.sectionHeaders]) { EmptyView() }
        let _: LazyHGrid<EmptyView> = LazyHGrid(rows: [item]) { EmptyView() }
        let _: LazyHGrid<EmptyView> = LazyHGrid(rows: [item], alignment: .top, spacing: 1, pinnedViews: .sectionFooters) { EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
