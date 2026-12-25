// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func same<T>(_: T.Type, _: T.Type) {}

private func requireSet<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}

@MainActor
func probe_SwiftUI_SafeAreaInsets_compile_HorizontalEdge_Set_members(_ r: Recorder) {
    let reference = {
        requireSet(HorizontalEdge.Set.self)
        same(HorizontalEdge.Set.RawValue.self, Int8.self)
        let _: [HorizontalEdge.Set] = [.leading, .trailing, .all]
        let _ = HorizontalEdge.Set(HorizontalEdge.trailing)
        let _: HorizontalEdge.Set = HorizontalEdge.Set(rawValue: 1)
        let _: Int8 = HorizontalEdge.Set.all.rawValue
        let _: HorizontalEdge.Set = [.leading, .trailing]
    }
    _ = reference
    r.record("compiles", true)
}
