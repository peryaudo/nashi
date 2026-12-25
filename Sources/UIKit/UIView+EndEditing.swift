// SPDX-License-Identifier: Apache-2.0

extension UIView {
    // The page of endEditing(_:): the first responder of this view or one inside it gives its status
    // up, without being asked when `force` is true; the result says whether it did.
    internal func endsEditing(_ force: Bool) -> Bool {
        guard let responder = ((self as? UIWindow) ?? window)?.focusedResponder,
              let focused = (responder as? UIView) ?? (responder as? UIViewController)?.viewIfLoaded,
              focused.isDescendant(of: self) else { return false }
        if responder.resignFirstResponder() { return true }
        guard force, responder.isFirstResponder else { return false }
        responder.focusOwner?.focusedResponder = nil
        responder.focusOwner = nil
        return true
    }
}
