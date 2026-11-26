// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how the text of an object's identifier relates to the object's address.
// The object is one whose address has a hexadecimal letter, so that the two cases of the letters differ.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_object_text(_ r: Recorder) {
    final class Box {}
    var kept: [Box] = []
    var chosen: Box? = nil
    while chosen == nil && kept.count < 256 {
        let box = Box()
        kept.append(box)
        let digits = String(UInt(bitPattern: Unmanaged.passUnretained(box).toOpaque()), radix: 16)
        if digits != digits.uppercased() {
            chosen = box
        }
    }
    guard let box = chosen else {
        r.record("foundAddressWithLetter", false)
        return
    }
    let text = CombineIdentifier(box).description
    let pointer = Unmanaged.passUnretained(box).toOpaque()
    let address = UInt(bitPattern: pointer)
    r.record("foundAddressWithLetter", true)
    r.record("isPointerText", text == "\(pointer)")
    r.record("isUnpaddedLowercaseHex", text == "0x" + String(address, radix: 16))
    r.record("isUnpaddedUppercaseHex", text == "0x" + String(address, radix: 16, uppercase: true))
    r.record("isDecimal", text == String(address))
    r.record("hasHexPrefix", text.hasPrefix("0x"))
}
