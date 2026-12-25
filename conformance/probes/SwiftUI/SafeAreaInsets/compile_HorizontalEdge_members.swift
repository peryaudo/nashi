// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func same<T>(_: T.Type, _: T.Type) {}

private func requireEdge<T: BitwiseCopyable & CaseIterable & Decodable & Encodable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_SafeAreaInsets_compile_HorizontalEdge_members(_ r: Recorder) {
    let reference = {
        requireEdge(HorizontalEdge.self)
        same(HorizontalEdge.RawValue.self, Int8.self)
        same(HorizontalEdge.AllCases.self, [HorizontalEdge].self)
        let _: [HorizontalEdge] = [.leading, .trailing]
        let _: [HorizontalEdge] = HorizontalEdge.allCases
        let _: Int8 = HorizontalEdge.leading.rawValue
        let _: HorizontalEdge? = HorizontalEdge(rawValue: 0)
    }
    _ = reference
    r.record("compiles", true)
}
