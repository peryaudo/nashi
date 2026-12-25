// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private func requireTarget<T: Hashable>(_: T.Type) {}
private func requireBehavior<T: ScrollTargetBehavior>(_: T) {}

private struct Rounding: ScrollTargetBehavior {
    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let _: ScrollTarget = context.originalTarget
        let _: CGVector = context.velocity
        let _: CGSize = context.contentSize
        let _: CGSize = context.containerSize
        let _: Axis.Set = context.axes
        let _: LayoutDirection = context.layoutDirection
        target.rect.origin.y.round()
        target.anchor = .top
    }
}

@MainActor
func probe_SwiftUI_ScrollPosition_compile_target_behaviors(_ r: Recorder) {
    requireTarget(ScrollTarget.self)
    let reference = {
        requireBehavior(Rounding())
        requireBehavior(PagingScrollTargetBehavior())
        requireBehavior(.paging)
        requireBehavior(.viewAligned)
        requireBehavior(.viewAligned(limitBehavior: .automatic))
        requireBehavior(ViewAlignedScrollTargetBehavior())
        requireBehavior(ViewAlignedScrollTargetBehavior(limitBehavior: .never))
        let _: [ViewAlignedScrollTargetBehavior.LimitBehavior] = [.automatic, .always, .alwaysByFew, .alwaysByOne, .never]
        if #available(iOS 26.0, *) {
            requireBehavior(.viewAligned(anchor: .center))
            requireBehavior(.viewAligned(limitBehavior: .always, anchor: nil))
            requireBehavior(ViewAlignedScrollTargetBehavior(anchor: .top))
            requireBehavior(ViewAlignedScrollTargetBehavior(limitBehavior: .never, anchor: .bottom))
        }
    }
    _ = reference
    r.record("compiles", true)
}
