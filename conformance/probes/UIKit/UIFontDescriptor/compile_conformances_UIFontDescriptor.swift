// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_conformances_UIFontDescriptor(_ r: Recorder) {
    func cVarArg<T: CVarArg>(_ type: T.Type) {}
    func debugDescribed<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    func described<T: CustomStringConvertible>(_ type: T.Type) {}
    func equatable<T: Equatable>(_ type: T.Type) {}
    func hashable<T: Hashable>(_ type: T.Type) {}
    func coding<T: NSCoding>(_ type: T.Type) {}
    func copying<T: NSCopying>(_ type: T.Type) {}
    func object<T: NSObjectProtocol>(_ type: T.Type) {}
    func secureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    func sendable<T: Sendable>(_ type: T.Type) {}
    func metatype<T: SendableMetatype>(_ type: T.Type) {}
    cVarArg(UIFontDescriptor.self)
    debugDescribed(UIFontDescriptor.self)
    described(UIFontDescriptor.self)
    equatable(UIFontDescriptor.self)
    hashable(UIFontDescriptor.self)
    coding(UIFontDescriptor.self)
    copying(UIFontDescriptor.self)
    object(UIFontDescriptor.self)
    secureCoding(UIFontDescriptor.self)
    sendable(UIFontDescriptor.self)
    metatype(UIFontDescriptor.self)
    let _: (NSCoder) -> UIFontDescriptor? = { UIFontDescriptor(coder: $0) }
    let _: () -> Bool = { UIFontDescriptor.supportsSecureCoding }
    let _: (UIFontDescriptor, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: (UIFontDescriptor, NSZone?) -> Any = { $0.copy(with: $1) }
    let _: (UIFontDescriptor, Any?) -> Bool = { $0.isEqual($1) }
    let _: (UIFontDescriptor) -> Int = { $0.hash }

    r.record("compiled", true)
}
