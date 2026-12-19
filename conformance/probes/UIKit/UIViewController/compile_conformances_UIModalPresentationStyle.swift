// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_conformances_UIModalPresentationStyle(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIModalPresentationStyle.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIModalPresentationStyle.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UIModalPresentationStyle.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UIModalPresentationStyle.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UIModalPresentationStyle.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UIModalPresentationStyle.self)
    r.record("compiled", true)
}
