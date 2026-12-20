// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_conformances_UINavigationItem_LargeTitleDisplayMode(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UINavigationItem.LargeTitleDisplayMode.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UINavigationItem.LargeTitleDisplayMode.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UINavigationItem.LargeTitleDisplayMode.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UINavigationItem.LargeTitleDisplayMode.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UINavigationItem.LargeTitleDisplayMode.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UINavigationItem.LargeTitleDisplayMode.self)
    r.record("compiled", true)
}
