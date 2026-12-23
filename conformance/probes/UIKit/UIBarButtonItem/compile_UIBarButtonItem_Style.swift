// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_Style(_ r: Recorder) {
    let _: UIBarButtonItem.Style.Type = UIBarButtonItem.Style.self
    let _: UIBarButtonItem.Style = .plain
    let _: UIBarButtonItem.Style = .prominent
    let _: UIBarButtonItem.Style = .bordered
    let _: UIBarButtonItem.Style = .done
    let _: (Int) -> UIBarButtonItem.Style? = { UIBarButtonItem.Style(rawValue: $0) }
    let _: (UIBarButtonItem.Style) -> Int = { $0.rawValue }
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIBarButtonItem.Style.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIBarButtonItem.Style.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UIBarButtonItem.Style.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UIBarButtonItem.Style.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UIBarButtonItem.Style.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UIBarButtonItem.Style.self)
    r.record("compiled", true)
}
