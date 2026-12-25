// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private func requireValue<T: Equatable & Sendable>(_: T.Type) {}
private func requireHashable<T: Hashable & Sendable>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ScrollPosition_compile_position_and_roles(_ r: Recorder) {
    requireValue(ScrollPosition.self)
    requireHashable(ScrollAnchorRole.self)
    let reference = {
        var position: ScrollPosition = ScrollPosition(idType: String.self)
        let _: ScrollPosition = ScrollPosition(id: 1, anchor: .center)
        let _: ScrollPosition = ScrollPosition(edge: .top)
        let _: ScrollPosition = ScrollPosition(x: 1)
        let _: ScrollPosition = ScrollPosition(y: 1)
        let _: Edge? = position.edge
        let _: CGPoint? = position.point
        let _: Bool = position.isPositionedByUser
        let _: (any Hashable & Sendable)? = position.viewID
        let _: String? = position.viewID(type: String.self)
        if #available(iOS 26.0, *) {
            let _: CGFloat? = position.x
            let _: CGFloat? = position.y
        }
        position.isPositionedByUser = true
        position.scrollTo(edge: .bottom)
        position.scrollTo(id: "a", anchor: nil)
        position.scrollTo(point: .zero)
        position.scrollTo(x: 2)
        position.scrollTo(x: 2, y: 3)
    }
    _ = reference
    let _: [ScrollAnchorRole] = [.initialOffset, .sizeChanges, .alignment]
    r.record("compiles", true)
}
