// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Plain: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor private func needs(_ content: some DynamicViewContent) {}

@MainActor private func length<D: Collection>(_ content: some DynamicViewContent<D>) {
    let _: D.Type = D.self
    let _: D = content.data
}

@MainActor
func probe_SwiftUI_ListStyling_compile_dynamic_content(_ r: Recorder) {
    let reference = { @MainActor in
        let rows = ForEach([1, 2], id: \.self) { Text(String($0)) }
        let _: [Int] = rows.data
        let _ = rows.onDelete(perform: { (_: IndexSet) in })
        let _ = rows.onDelete(perform: nil)
        let _ = rows.onMove(perform: { (_: IndexSet, _: Int) in })
        let _ = rows.onMove(perform: nil)
        let _ = rows.onDelete(perform: { _ in }).onMove(perform: { _, _ in })
        let modified = rows.modifier(Plain())
        let _: [Int] = modified.data
        needs(rows)
        needs(modified)
        length(rows)
    }
    _ = reference
    r.record("compiles", true)
}
