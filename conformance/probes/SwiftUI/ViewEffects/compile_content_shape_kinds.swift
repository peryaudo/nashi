// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireAll<T: OptionSet & SetAlgebra & Equatable & Sendable & ExpressibleByArrayLiteral>(_ value: T) {}

@MainActor
func probe_SwiftUI_ViewEffects_compile_content_shape_kinds(_ r: Recorder) {
    let kinds: ContentShapeKinds = [.interaction, .dragPreview, .contextMenuPreview, .hoverEffect, .accessibility]
    let raw: Int = kinds.rawValue
    let other = ContentShapeKinds(rawValue: raw)
    requireAll(other)
    r.record("compiles", true)
}
