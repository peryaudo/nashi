// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UITextField_compile_UITextField_inventory_conformances(_ r: Recorder) {
    func check0<T: CALayerDelegate>(_ type: T.Type) {}
    check0(UITextField.self)
    func check1<T: CVarArg>(_ type: T.Type) {}
    check1(UITextField.self)
    func check2<T: Copyable>(_ type: T.Type) {}
    check2(UITextField.self)
    func check3<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    check3(UITextField.self)
    func check4<T: CustomStringConvertible>(_ type: T.Type) {}
    check4(UITextField.self)
    func check5<T: Equatable>(_ type: T.Type) {}
    check5(UITextField.self)
    func check6<T: Escapable>(_ type: T.Type) {}
    check6(UITextField.self)
    func check7<T: Hashable>(_ type: T.Type) {}
    check7(UITextField.self)
    func check8<T: NSCoding>(_ type: T.Type) {}
    check8(UITextField.self)
    func check9<T: NSObjectProtocol>(_ type: T.Type) {}
    check9(UITextField.self)
    func check10<T: Sendable>(_ type: T.Type) {}
    check10(UITextField.self)
    func check11<T: SendableMetatype>(_ type: T.Type) {}
    check11(UITextField.self)
    func check12<T: UIAccessibilityIdentification>(_ type: T.Type) {}
    check12(UITextField.self)
    func check13<T: UIActivityItemsConfigurationProviding>(_ type: T.Type) {}
    check13(UITextField.self)
    func check14<T: UIAppearance>(_ type: T.Type) {}
    check14(UITextField.self)
    func check15<T: UIAppearanceContainer>(_ type: T.Type) {}
    check15(UITextField.self)
    func check16<T: UIContentSizeCategoryAdjusting>(_ type: T.Type) {}
    check16(UITextField.self)
    func check17<T: UIContextMenuInteractionDelegate>(_ type: T.Type) {}
    check17(UITextField.self)
    func check18<T: UICoordinateSpace>(_ type: T.Type) {}
    check18(UITextField.self)
    func check19<T: UIDynamicItem>(_ type: T.Type) {}
    check19(UITextField.self)
    func check20<T: UIFocusEnvironment>(_ type: T.Type) {}
    check20(UITextField.self)
    func check21<T: UIFocusItem>(_ type: T.Type) {}
    check21(UITextField.self)
    func check22<T: UIFocusItemContainer>(_ type: T.Type) {}
    check22(UITextField.self)
    func check23<T: UILargeContentViewerItem>(_ type: T.Type) {}
    check23(UITextField.self)
    func check24<T: UILetterformAwareAdjusting>(_ type: T.Type) {}
    check24(UITextField.self)
    func check25<T: UIPasteConfigurationSupporting>(_ type: T.Type) {}
    check25(UITextField.self)
    func check26<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    check26(UITextField.self)
    func check27<T: UIResponderStandardEditActions>(_ type: T.Type) {}
    check27(UITextField.self)
    func check28<T: UITextDraggable>(_ type: T.Type) {}
    check28(UITextField.self)
    func check29<T: UITextDroppable>(_ type: T.Type) {}
    check29(UITextField.self)
    func check30<T: UITextInput>(_ type: T.Type) {}
    check30(UITextField.self)
    func check31<T: UITextPasteConfigurationSupporting>(_ type: T.Type) {}
    check31(UITextField.self)
    func check32<T: UITraitChangeObservable>(_ type: T.Type) {}
    check32(UITextField.self)
    func check33<T: UITraitEnvironment>(_ type: T.Type) {}
    check33(UITextField.self)
    func check34<T: UIUserActivityRestoring>(_ type: T.Type) {}
    check34(UITextField.self)
    r.record("compiled", true)
}
