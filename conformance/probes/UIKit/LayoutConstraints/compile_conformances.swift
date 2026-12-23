// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_conformances(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(NSLayoutConstraint.self)
    require0(NSLayoutAnchor<AnyObject>.self)
    require0(NSLayoutXAxisAnchor.self)
    require0(NSLayoutYAxisAnchor.self)
    require0(NSLayoutDimension.self)
    require0(UILayoutGuide.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(NSLayoutConstraint.self)
    require1(NSLayoutAnchor<AnyObject>.self)
    require1(NSLayoutXAxisAnchor.self)
    require1(NSLayoutYAxisAnchor.self)
    require1(NSLayoutDimension.self)
    require1(UILayoutGuide.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(NSLayoutConstraint.self)
    require2(NSLayoutAnchor<AnyObject>.self)
    require2(NSLayoutXAxisAnchor.self)
    require2(NSLayoutYAxisAnchor.self)
    require2(NSLayoutDimension.self)
    require2(UILayoutGuide.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(NSLayoutConstraint.self)
    require3(NSLayoutAnchor<AnyObject>.self)
    require3(NSLayoutXAxisAnchor.self)
    require3(NSLayoutYAxisAnchor.self)
    require3(NSLayoutDimension.self)
    require3(UILayoutGuide.self)
    require3(NSLayoutConstraint.Relation.self)
    require3(NSLayoutConstraint.Attribute.self)
    require3(NSLayoutConstraint.Axis.self)
    require3(NSLayoutConstraint.FormatOptions.self)
    require3(UILayoutPriority.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(NSLayoutConstraint.self)
    require4(NSLayoutAnchor<AnyObject>.self)
    require4(NSLayoutXAxisAnchor.self)
    require4(NSLayoutYAxisAnchor.self)
    require4(NSLayoutDimension.self)
    require4(UILayoutGuide.self)
    require4(NSLayoutConstraint.Relation.self)
    require4(NSLayoutConstraint.Attribute.self)
    require4(NSLayoutConstraint.Axis.self)
    require4(UILayoutPriority.self)
    func require5<T: NSObjectProtocol>(_ type: T.Type) {}
    require5(NSLayoutConstraint.self)
    require5(NSLayoutAnchor<AnyObject>.self)
    require5(NSLayoutXAxisAnchor.self)
    require5(NSLayoutYAxisAnchor.self)
    require5(NSLayoutDimension.self)
    require5(UILayoutGuide.self)
    func require6<T: Sendable>(_ type: T.Type) {}
    require6(NSLayoutConstraint.self)
    require6(NSLayoutAnchor<AnyObject>.self)
    require6(NSLayoutXAxisAnchor.self)
    require6(NSLayoutYAxisAnchor.self)
    require6(NSLayoutDimension.self)
    require6(UILayoutGuide.self)
    require6(NSLayoutConstraint.Relation.self)
    require6(NSLayoutConstraint.Attribute.self)
    require6(NSLayoutConstraint.Axis.self)
    require6(NSLayoutConstraint.FormatOptions.self)
    require6(UILayoutPriority.self)
    func require7<T: SendableMetatype>(_ type: T.Type) {}
    require7(NSLayoutXAxisAnchor.self)
    require7(NSLayoutYAxisAnchor.self)
    require7(NSLayoutDimension.self)
    require7(NSLayoutConstraint.Relation.self)
    require7(NSLayoutConstraint.Attribute.self)
    require7(NSLayoutConstraint.Axis.self)
    require7(NSLayoutConstraint.FormatOptions.self)
    require7(UILayoutPriority.self)
    func require8<T: NSCoding>(_ type: T.Type) {}
    require8(NSLayoutAnchor<AnyObject>.self)
    require8(NSLayoutXAxisAnchor.self)
    require8(NSLayoutYAxisAnchor.self)
    require8(NSLayoutDimension.self)
    require8(UILayoutGuide.self)
    func require9<T: NSCopying>(_ type: T.Type) {}
    require9(NSLayoutAnchor<AnyObject>.self)
    require9(NSLayoutXAxisAnchor.self)
    require9(NSLayoutYAxisAnchor.self)
    require9(NSLayoutDimension.self)
    func require10<T: BitwiseCopyable>(_ type: T.Type) {}
    require10(NSLayoutConstraint.Relation.self)
    require10(NSLayoutConstraint.Attribute.self)
    require10(NSLayoutConstraint.Axis.self)
    require10(NSLayoutConstraint.FormatOptions.self)
    require10(UILayoutPriority.self)
    func require11<T: RawRepresentable>(_ type: T.Type) {}
    require11(NSLayoutConstraint.Relation.self)
    require11(NSLayoutConstraint.Attribute.self)
    require11(NSLayoutConstraint.Axis.self)
    require11(NSLayoutConstraint.FormatOptions.self)
    require11(UILayoutPriority.self)
    func require12<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
    require12(NSLayoutConstraint.FormatOptions.self)
    func require13<T: OptionSet>(_ type: T.Type) {}
    require13(NSLayoutConstraint.FormatOptions.self)
    func require14<T: SetAlgebra>(_ type: T.Type) {}
    require14(NSLayoutConstraint.FormatOptions.self)
    func require15<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    require15(UILayoutGuide.self)
    func require16<T: Comparable>(_ type: T.Type) {}
    require16(UILayoutPriority.self)
    r.record("compiled", true)
}
