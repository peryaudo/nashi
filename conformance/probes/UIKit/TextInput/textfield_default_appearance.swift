// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func requireStyleConformances<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype & BitwiseCopyable>(_: T.Type) {}

@MainActor
func probe_UIKit_TextInput_textfield_default_appearance(_ r: Recorder) {
    requireStyleConformances(UITextField.BorderStyle.self)
    let _: (Int) -> UITextField.BorderStyle? = { UITextField.BorderStyle(rawValue: $0) }
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    func rgba(_ color: UIColor?, _ style: UIUserInterfaceStyle) -> [Double] {
        guard let color else { return [] }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return [] }
        return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let textColor: UIColor? = field.textColor
    r.record("textColorLight", rgba(textColor, .light))
    r.record("textColorDark", rgba(textColor, .dark))
    let font: UIFont? = field.font
    r.record("fontIsBody", font == UIFont.preferredFont(forTextStyle: .body))
    r.record("fontSize", Double(font?.pointSize ?? -1))
    let alignment: NSTextAlignment = field.textAlignment
    r.record("alignment", alignment.rawValue)
    let border: UITextField.BorderStyle = field.borderStyle
    r.record("borderStyle", border.rawValue)
    let secure: Bool = field.isSecureTextEntry
    r.record("secure", secure)
}
