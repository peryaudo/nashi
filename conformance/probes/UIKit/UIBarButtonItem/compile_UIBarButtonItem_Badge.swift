// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_Badge(_ r: Recorder) {
    let _: (Int) -> UIBarButtonItem.Badge = { UIBarButtonItem.Badge.count($0) }
    let _: () -> UIBarButtonItem.Badge = { UIBarButtonItem.Badge.indicator() }
    let _: (String) -> UIBarButtonItem.Badge = { UIBarButtonItem.Badge.string($0) }
    let _: (UIBarButtonItem.Badge, UIBarButtonItem.Badge) -> Bool = { $0 == $1 }
    let _: (UIBarButtonItem.Badge) -> String? = { $0.stringValue }
    let _: (inout UIBarButtonItem.Badge, UIColor?) -> Void = { $0.backgroundColor = $1; $0.foregroundColor = $1 }
    let _: (UIBarButtonItem.Badge) -> [UIColor?] = { [$0.backgroundColor, $0.foregroundColor] }
    let _: (inout UIBarButtonItem.Badge, UIFont?) -> Void = { $0.font = $1 }
    let _: (UIBarButtonItem.Badge) -> UIFont? = { $0.font }
    func require0<T: Equatable>(_ type: T.Type) {}
    require0(UIBarButtonItem.Badge.self)
    func require1<T: Sendable>(_ type: T.Type) {}
    require1(UIBarButtonItem.Badge.self)
    func require2<T: SendableMetatype>(_ type: T.Type) {}
    require2(UIBarButtonItem.Badge.self)
    r.record("compiled", true)
}
