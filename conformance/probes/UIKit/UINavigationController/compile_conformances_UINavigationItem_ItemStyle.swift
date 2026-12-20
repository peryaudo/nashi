// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_conformances_UINavigationItem_ItemStyle(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UINavigationItem.ItemStyle.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UINavigationItem.ItemStyle.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UINavigationItem.ItemStyle.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UINavigationItem.ItemStyle.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UINavigationItem.ItemStyle.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UINavigationItem.ItemStyle.self)
    r.record("compiled", true)
}
