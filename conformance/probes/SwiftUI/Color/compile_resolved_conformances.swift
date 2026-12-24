// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_resolved_conformances(_ r: Recorder) {
    func animatable<T: Animatable>(_: T.Type) {}
    func text<T: CustomStringConvertible>(_: T.Type) {}
    func coded<T: Decodable & Encodable>(_: T.Type) {}
    func compared<T: Equatable & Hashable>(_: T.Type) {}
    func sent<T: Sendable & SendableMetatype>(_: T.Type) {}
    func styled<T: ShapeStyle>(_: T.Type) {}
    animatable(Color.Resolved.self)
    text(Color.Resolved.self)
    coded(Color.Resolved.self)
    compared(Color.Resolved.self)
    sent(Color.Resolved.self)
    styled(Color.Resolved.self)
    r.record("compiles", true)
}
