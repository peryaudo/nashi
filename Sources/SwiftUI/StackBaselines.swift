// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/CustomFonts.md, "Baselines": where a stack places its views.

import Foundation

/// The height a baseline alignment gives views of these sizes; nil for any other alignment.
@MainActor internal func baselineHeight(_ children: [ViewLayout], sizes: [CGSize], alignment: Alignment) -> CGFloat? {
    guard alignment.vertical.baseline != .unaligned else { return nil }
    return ViewLayout.alignedTops(children, sizes: sizes, by: alignment.vertical.baseline).height
}

/// The places of a stack's views: along `axis` in order with the gaps between, else by the alignment.
@MainActor internal func stackFrames(_ children: [ViewLayout], sizes: [CGSize], in rect: CGRect, axis: Bool?,
                                     alignment: Alignment, environment: EnvironmentValues, gap: (Int) -> CGFloat) -> [CGRect] {
    let baseline = axis == false ? .unaligned : alignment.vertical.baseline
    let tops = baseline == .unaligned ? nil : ViewLayout.alignedTops(children, sizes: sizes, by: baseline).tops
    // The baselines place the views; the rest of the alignment places them across.
    let across = tops == nil ? alignment : Alignment(horizontal: alignment.horizontal, vertical: .top)
    let rtl = environment.layoutDirection == .rightToLeft
    var offset: CGFloat = 0
    return children.indices.map { index in
        let size = sizes[index]
        var frame = placed(size, in: rect, alignment: across, environment: environment)
        if let axis {
            if axis { frame.origin.x = rtl ? rect.maxX - offset - size.width : rect.minX + offset }
            else { frame.origin.y = rect.minY + offset }
            offset += axis ? size.width : size.height
            if index + 1 < children.count { offset += gap(index) }
        }
        if let tops { frame.origin.y = rect.minY + tops[index] }
        return frame
    }
}

extension ViewLayout {
    /// This stack with the baselines of its views, unknown when those of any view are.
    func withStackBaselines(of children: [ViewLayout], frames: @escaping @MainActor (CGSize) -> [CGRect]) -> ViewLayout {
        guard children.allSatisfy({ $0.baselines != nil }) else { return self }
        var result = self
        result.baselines = { size in
            TextBaselines.combined(zip(children, frames(size)).compactMap { child, frame in
                child.baselines?(frame.size)?.offset(by: frame.minY)
            })
        }
        return result
    }
}
