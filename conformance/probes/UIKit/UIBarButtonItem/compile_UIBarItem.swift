// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarItem(_ r: Recorder) {
    let _: UIBarItem.Type = UIBarItem.self
    let _: () -> UIBarItem = { UIBarItem() }
    let _: (NSCoder) -> UIBarItem? = { UIBarItem(coder: $0) }
    let _: (UIBarItem, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: (UIBarItem) -> String? = { $0.title }
    let _: (UIBarItem, String?) -> Void = { $0.title = $1 }
    let _: (UIBarItem) -> UIImage? = { $0.image }
    let _: (UIBarItem, UIImage?) -> Void = { $0.image = $1 }
    let _: (UIBarItem) -> UIImage? = { $0.landscapeImagePhone }
    let _: (UIBarItem, UIImage?) -> Void = { $0.landscapeImagePhone = $1 }
    let _: (UIBarItem) -> UIImage? = { $0.largeContentSizeImage }
    let _: (UIBarItem, UIImage?) -> Void = { $0.largeContentSizeImage = $1 }
    let _: (UIBarItem) -> UIEdgeInsets = { $0.imageInsets }
    let _: (UIBarItem, UIEdgeInsets) -> Void = { $0.imageInsets = $1 }
    let _: (UIBarItem) -> UIEdgeInsets = { $0.landscapeImagePhoneInsets }
    let _: (UIBarItem, UIEdgeInsets) -> Void = { $0.landscapeImagePhoneInsets = $1 }
    let _: (UIBarItem) -> UIEdgeInsets = { $0.largeContentSizeImageInsets }
    let _: (UIBarItem, UIEdgeInsets) -> Void = { $0.largeContentSizeImageInsets = $1 }
    let _: (UIBarItem) -> Bool = { $0.isEnabled }
    let _: (UIBarItem, Bool) -> Void = { $0.isEnabled = $1 }
    let _: (UIBarItem) -> Int = { $0.tag }
    let _: (UIBarItem, Int) -> Void = { $0.tag = $1 }
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UIBarItem.self)
    require0(UIBarButtonItem.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UIBarItem.self)
    require1(UIBarButtonItem.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UIBarItem.self)
    require2(UIBarButtonItem.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UIBarItem.self)
    require3(UIBarButtonItem.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UIBarItem.self)
    require4(UIBarButtonItem.self)
    func require5<T: NSCoding>(_ type: T.Type) {}
    require5(UIBarItem.self)
    require5(UIBarButtonItem.self)
    func require6<T: NSObjectProtocol>(_ type: T.Type) {}
    require6(UIBarItem.self)
    require6(UIBarButtonItem.self)
    func require7<T: Sendable>(_ type: T.Type) {}
    require7(UIBarItem.self)
    require7(UIBarButtonItem.self)
    r.record("compiled", true)
}
