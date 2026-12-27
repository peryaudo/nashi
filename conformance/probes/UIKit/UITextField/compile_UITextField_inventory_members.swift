// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UITextField_compile_UITextField_inventory_members(_ r: Recorder) {
    let _: (UITextField) -> NSAttributedString? = { $0.attributedText }
    let _: (UITextField, NSAttributedString?) -> Void = { $0.attributedText = $1 }
    let _: (UITextField) -> NSAttributedString? = { $0.attributedPlaceholder }
    let _: (UITextField, NSAttributedString?) -> Void = { $0.attributedPlaceholder = $1 }
    let _: (UITextField) -> [NSAttributedString.Key: Any] = { $0.defaultTextAttributes }
    let _: (UITextField, [NSAttributedString.Key: Any]) -> Void = { $0.defaultTextAttributes = $1 }
    let _: (UITextField) -> [NSAttributedString.Key: Any]? = { $0.typingAttributes }
    let _: (UITextField, [NSAttributedString.Key: Any]?) -> Void = { $0.typingAttributes = $1 }
    let _: (UITextField) -> Bool = { $0.adjustsFontSizeToFitWidth }
    let _: (UITextField, Bool) -> Void = { $0.adjustsFontSizeToFitWidth = $1 }
    let _: (UITextField) -> CGFloat = { $0.minimumFontSize }
    let _: (UITextField, CGFloat) -> Void = { $0.minimumFontSize = $1 }
    let _: (UITextField) -> UILetterformAwareSizingRule = { $0.sizingRule }
    let _: (UITextField, UILetterformAwareSizingRule) -> Void = { $0.sizingRule = $1 }
    let _: (UITextField) -> Bool = { $0.clearsOnBeginEditing }
    let _: (UITextField, Bool) -> Void = { $0.clearsOnBeginEditing = $1 }
    let _: (UITextField) -> Bool = { $0.clearsOnInsertion }
    let _: (UITextField, Bool) -> Void = { $0.clearsOnInsertion = $1 }
    let _: (UITextField) -> Bool = { $0.allowsEditingTextAttributes }
    let _: (UITextField, Bool) -> Void = { $0.allowsEditingTextAttributes = $1 }
    let _: (UITextField) -> UIImage? = { $0.background }
    let _: (UITextField, UIImage?) -> Void = { $0.background = $1 }
    let _: (UITextField) -> UIImage? = { $0.disabledBackground }
    let _: (UITextField, UIImage?) -> Void = { $0.disabledBackground = $1 }
    let _: (UITextField) -> UITextField.ViewMode = { $0.clearButtonMode }
    let _: (UITextField, UITextField.ViewMode) -> Void = { $0.clearButtonMode = $1 }
    let _: (UITextField) -> UIView? = { $0.leftView }
    let _: (UITextField, UIView?) -> Void = { $0.leftView = $1 }
    let _: (UITextField) -> UITextField.ViewMode = { $0.leftViewMode }
    let _: (UITextField, UITextField.ViewMode) -> Void = { $0.leftViewMode = $1 }
    let _: (UITextField) -> UIView? = { $0.rightView }
    let _: (UITextField, UIView?) -> Void = { $0.rightView = $1 }
    let _: (UITextField) -> UITextField.ViewMode = { $0.rightViewMode }
    let _: (UITextField, UITextField.ViewMode) -> Void = { $0.rightViewMode = $1 }
    let _: (UITextField) -> UIView? = { $0.inputView }
    let _: (UITextField, UIView?) -> Void = { $0.inputView = $1 }
    let _: (UITextField) -> UIView? = { $0.inputAccessoryView }
    let _: (UITextField, UIView?) -> Void = { $0.inputAccessoryView = $1 }
    let _: (UITextField) -> Any = { $0.interactionState }
    let _: (UITextField, Any) -> Void = { $0.interactionState = $1 }
    let _: (UITextField) -> Bool = { $0.isEditing }
    let _: (UITextField, CGRect) -> Void = { $0.drawPlaceholder(in: $1) }
    let _: (UITextField, CGRect) -> CGRect = { $0.borderRect(forBounds: $1) }
    let _: (UITextField, CGRect) -> CGRect = { $0.editingRect(forBounds: $1) }
    let _: (UITextField, CGRect) -> CGRect = { $0.clearButtonRect(forBounds: $1) }
    let _: (UITextField, CGRect) -> CGRect = { $0.leftViewRect(forBounds: $1) }
    let _: (UITextField, CGRect) -> CGRect = { $0.rightViewRect(forBounds: $1) }
    let _: () -> String = { UITextField.didEndEditingReasonUserInfoKey }
    let _: () -> NSNotification.Name = { UITextField.textDidBeginEditingNotification }
    let _: () -> NSNotification.Name = { UITextField.textDidChangeNotification }
    let _: () -> NSNotification.Name = { UITextField.textDidEndEditingNotification }
    let _: [UITextField.ViewMode] = [.never, .whileEditing, .unlessEditing, .always]
    let _: (Int) -> UITextField.ViewMode? = { UITextField.ViewMode(rawValue: $0) }
    let _: (UITextField.ViewMode) -> Int = { $0.rawValue }
    func check0<T: BitwiseCopyable>(_ type: T.Type) {}
    check0(UITextField.ViewMode.self)
    func check1<T: Equatable>(_ type: T.Type) {}
    check1(UITextField.ViewMode.self)
    func check2<T: Hashable>(_ type: T.Type) {}
    check2(UITextField.ViewMode.self)
    func check3<T: RawRepresentable>(_ type: T.Type) {}
    check3(UITextField.ViewMode.self)
    func check4<T: Sendable>(_ type: T.Type) {}
    check4(UITextField.ViewMode.self)
    func check5<T: SendableMetatype>(_ type: T.Type) {}
    check5(UITextField.ViewMode.self)
    if #available(iOS 26.0, *) {
        _ = UITextField.TextDidBeginEditingMessage.self
        _ = UITextField.TextDidChangeMessage.self
        _ = UITextField.TextDidEndEditingMessage.self
    }
    r.record("compiled", true)
}
