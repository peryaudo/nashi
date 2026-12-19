// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_conformances_UIImageView(_ r: Recorder) {
    func check0<T: CVarArg>(_ type: T.Type) {}
    check0(UIImageView.self)
    func check1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    check1(UIImageView.self)
    func check2<T: CustomStringConvertible>(_ type: T.Type) {}
    check2(UIImageView.self)
    func check3<T: Equatable>(_ type: T.Type) {}
    check3(UIImageView.self)
    func check4<T: Hashable>(_ type: T.Type) {}
    check4(UIImageView.self)
    func check5<T: NSObjectProtocol>(_ type: T.Type) {}
    check5(UIImageView.self)
    func check6<T: CALayerDelegate>(_ type: T.Type) {}
    check6(UIImageView.self)
    func check7<T: NSCoding>(_ type: T.Type) {}
    check7(UIImageView.self)
    func check8<T: Sendable>(_ type: T.Type) {}
    check8(UIImageView.self)
    func check9<T: SendableMetatype>(_ type: T.Type) {}
    check9(UIImageView.self)
    func check10<T: UIAccessibilityIdentification>(_ type: T.Type) {}
    check10(UIImageView.self)
    func check11<T: UIActivityItemsConfigurationProviding>(_ type: T.Type) {}
    check11(UIImageView.self)
    func check12<T: UIAppearance>(_ type: T.Type) {}
    check12(UIImageView.self)
    func check13<T: UIAppearanceContainer>(_ type: T.Type) {}
    check13(UIImageView.self)
    func check14<T: UICoordinateSpace>(_ type: T.Type) {}
    check14(UIImageView.self)
    func check15<T: UIDynamicItem>(_ type: T.Type) {}
    check15(UIImageView.self)
    func check16<T: UIFocusEnvironment>(_ type: T.Type) {}
    check16(UIImageView.self)
    func check17<T: UIFocusItem>(_ type: T.Type) {}
    check17(UIImageView.self)
    func check18<T: UIFocusItemContainer>(_ type: T.Type) {}
    check18(UIImageView.self)
    func check19<T: UILargeContentViewerItem>(_ type: T.Type) {}
    check19(UIImageView.self)
    func check20<T: UIPasteConfigurationSupporting>(_ type: T.Type) {}
    check20(UIImageView.self)
    func check21<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    check21(UIImageView.self)
    func check22<T: UIResponderStandardEditActions>(_ type: T.Type) {}
    check22(UIImageView.self)
    func check23<T: UITraitChangeObservable>(_ type: T.Type) {}
    check23(UIImageView.self)
    func check24<T: UITraitEnvironment>(_ type: T.Type) {}
    check24(UIImageView.self)
    func check25<T: UIUserActivityRestoring>(_ type: T.Type) {}
    check25(UIImageView.self)
    func check26<T: UIAccessibilityContentSizeCategoryImageAdjusting>(_ type: T.Type) {}
    check26(UIImageView.self)
    r.record("compiled", true)
}
