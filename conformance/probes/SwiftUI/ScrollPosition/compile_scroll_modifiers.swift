// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

@MainActor
func probe_SwiftUI_ScrollPosition_compile_scroll_modifiers(_ r: Recorder) {
    struct Use: View {
        @State var position = ScrollPosition()
        @State var id: String? = nil
        var body: some View {
            ScrollView {
                VStack { Color.red }.scrollTargetLayout()
                VStack { Color.blue }.scrollTargetLayout(isEnabled: false)
            }
            .scrollPosition($position)
            .scrollPosition($position, anchor: .top)
            .scrollPosition(id: $id)
            .scrollPosition(id: $id, anchor: .bottom)
            .defaultScrollAnchor(.center)
            .defaultScrollAnchor(nil, for: .alignment)
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, _ in }
            .onScrollPhaseChange { _, _ in }
            .onScrollPhaseChange { _, _, _ in }
            .scrollTargetBehavior(.paging)
            .scrollDismissesKeyboard(.interactively)
        }
    }
    let reference = { Use().body }
    _ = reference
    r.record("compiles", true)
}
