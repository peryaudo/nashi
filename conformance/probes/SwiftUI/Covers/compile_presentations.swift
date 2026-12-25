// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private func presentationValues<Value: Equatable & Hashable & Sendable & SendableMetatype>(_: Value.Type) {}

private struct Choice: Identifiable {
    let id: Int
}

private struct Tall: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? {
        let maximum: CGFloat = context.maxDetentValue
        let scheme: ColorScheme = context.colorScheme
        return scheme == .dark ? maximum : nil
    }
}

@MainActor
func probe_SwiftUI_Covers_compile_presentations(_ r: Recorder) {
    presentationValues(PresentationDetent.self)
    let context: Tall.Context.Type = PresentationDetent.Context.self
    let heightOf = { (value: PresentationDetent.Context) -> CGFloat? in Tall.height(in: value) }
    let sheetPlain = { (base: Color, item: Binding<Choice?>) in
        base.sheet(item: item) { choice in Text(String(choice.id)) }
    }
    let sheetFull = { (base: Color, item: Binding<Choice?>, done: @escaping () -> Void) in
        base.sheet(item: item, onDismiss: done, content: { _ in
            Color.red
            Color.clear
        })
    }
    let coverPlain = { (base: Color, item: Binding<Choice?>) in
        base.fullScreenCover(item: item) { _ in Color.red }
    }
    let coverFull = { (base: Color, item: Binding<Choice?>, done: @escaping () -> Void) in
        base.fullScreenCover(item: item, onDismiss: done, content: { _ in EmptyView() })
    }
    let coverNil = { (base: Color, item: Binding<Choice?>) in
        base.fullScreenCover(item: item, onDismiss: nil) { _ in Color.red }
    }
    let detents = { (base: Color) in
        base.presentationDetents([.large, .medium, .height(1), .fraction(0.5), .custom(Tall.self)])
    }
    let selection = { (base: Color, chosen: Binding<PresentationDetent>) in
        base.presentationDetents([.large, .medium], selection: chosen)
    }
    let indicator = { (base: Color) in
        base.presentationDragIndicator(.automatic)
            .presentationDragIndicator(.visible)
            .presentationDragIndicator(.hidden)
    }
    let dismissal = { (base: Color) in
        base.interactiveDismissDisabled()
            .interactiveDismissDisabled(false)
    }
    _ = (context, heightOf, sheetPlain, sheetFull, coverPlain, coverFull, coverNil, detents, selection,
         indicator, dismissal)
    r.record("compiles", true)
}
