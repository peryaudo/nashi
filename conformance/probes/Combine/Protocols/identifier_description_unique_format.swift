// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the form of the text of an identifier made by init().
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_unique_format(_ r: Recorder) {
    let a = CombineIdentifier()
    let b = CombineIdentifier()
    let text = a.description
    let digits = text.hasPrefix("0x") ? String(text.dropFirst(2)) : text
    r.record("hasHexPrefix", text.hasPrefix("0x"))
    r.record("isHexNumber", UInt64(digits, radix: 16) != nil)
    r.record("isDecimalNumber", UInt64(text, radix: 10) != nil)
    r.record("differsFromNext", text != b.description)
    r.record("copyHasSameText", text == a.description)
}
