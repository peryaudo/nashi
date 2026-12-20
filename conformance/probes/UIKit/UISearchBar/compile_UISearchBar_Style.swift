// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UISearchBar_compile_UISearchBar_Style(_ r: Recorder) {
    func check<T: BitwiseCopyable & RawRepresentable & Hashable & Sendable & SendableMetatype>(_ type: T.Type) where T.RawValue == UInt {}
    check(UISearchBar.Style.self)
    let _: UISearchBar.Style = .default
    let _: UISearchBar.Style = .prominent
    let _: UISearchBar.Style = .minimal
    let _: (UInt) -> UISearchBar.Style? = { UISearchBar.Style(rawValue: $0) }
    let _: (UISearchBar.Style) -> UInt = { $0.rawValue }
    r.record("compiled", true)
}
