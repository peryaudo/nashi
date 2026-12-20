// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_protocols_UINavigationBar(_ r: Recorder) {
    func require0<T: CALayerDelegate>(_ type: T.Type) {}
    require0(UINavigationBar.self)
    func require1<T: UIAccessibilityIdentification>(_ type: T.Type) {}
    require1(UINavigationBar.self)
    func require2<T: UIActivityItemsConfigurationProviding>(_ type: T.Type) {}
    require2(UINavigationBar.self)
    func require3<T: UIAppearance>(_ type: T.Type) {}
    require3(UINavigationBar.self)
    func require4<T: UIAppearanceContainer>(_ type: T.Type) {}
    require4(UINavigationBar.self)
    func require5<T: UIBarPositioning>(_ type: T.Type) {}
    require5(UINavigationBar.self)
    func require6<T: UICoordinateSpace>(_ type: T.Type) {}
    require6(UINavigationBar.self)
    func require7<T: UIDynamicItem>(_ type: T.Type) {}
    require7(UINavigationBar.self)
    func require8<T: UIFocusEnvironment>(_ type: T.Type) {}
    require8(UINavigationBar.self)
    func require9<T: UIFocusItem>(_ type: T.Type) {}
    require9(UINavigationBar.self)
    func require10<T: UIFocusItemContainer>(_ type: T.Type) {}
    require10(UINavigationBar.self)
    func require11<T: UILargeContentViewerItem>(_ type: T.Type) {}
    require11(UINavigationBar.self)
    func require12<T: UIPasteConfigurationSupporting>(_ type: T.Type) {}
    require12(UINavigationBar.self)
    func require13<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    require13(UINavigationBar.self)
    func require14<T: UIResponderStandardEditActions>(_ type: T.Type) {}
    require14(UINavigationBar.self)
    func require15<T: UITraitChangeObservable>(_ type: T.Type) {}
    require15(UINavigationBar.self)
    func require16<T: UITraitEnvironment>(_ type: T.Type) {}
    require16(UINavigationBar.self)
    func require17<T: UIUserActivityRestoring>(_ type: T.Type) {}
    require17(UINavigationBar.self)
    r.record("compiled", true)
}
