// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_protocols_UIScrollView(_ r: Recorder) {
    func check0<T: CALayerDelegate>(_ type: T.Type) {}
    check0(UIScrollView.self)
    func check1<T: UIAccessibilityIdentification>(_ type: T.Type) {}
    check1(UIScrollView.self)
    func check2<T: UIActivityItemsConfigurationProviding>(_ type: T.Type) {}
    check2(UIScrollView.self)
    func check3<T: UIAppearance>(_ type: T.Type) {}
    check3(UIScrollView.self)
    func check4<T: UIAppearanceContainer>(_ type: T.Type) {}
    check4(UIScrollView.self)
    func check5<T: UICoordinateSpace>(_ type: T.Type) {}
    check5(UIScrollView.self)
    func check6<T: UIDynamicItem>(_ type: T.Type) {}
    check6(UIScrollView.self)
    func check7<T: UIFocusEnvironment>(_ type: T.Type) {}
    check7(UIScrollView.self)
    func check8<T: UIFocusItem>(_ type: T.Type) {}
    check8(UIScrollView.self)
    func check9<T: UIFocusItemContainer>(_ type: T.Type) {}
    check9(UIScrollView.self)
    func check10<T: UIFocusItemScrollableContainer>(_ type: T.Type) {}
    check10(UIScrollView.self)
    func check11<T: UILargeContentViewerItem>(_ type: T.Type) {}
    check11(UIScrollView.self)
    func check12<T: UIPasteConfigurationSupporting>(_ type: T.Type) {}
    check12(UIScrollView.self)
    func check13<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    check13(UIScrollView.self)
    func check14<T: UIResponderStandardEditActions>(_ type: T.Type) {}
    check14(UIScrollView.self)
    func check15<T: UITraitChangeObservable>(_ type: T.Type) {}
    check15(UIScrollView.self)
    func check16<T: UITraitEnvironment>(_ type: T.Type) {}
    check16(UIScrollView.self)
    func check17<T: UIUserActivityRestoring>(_ type: T.Type) {}
    check17(UIScrollView.self)
    r.record("compiled", true)
}
