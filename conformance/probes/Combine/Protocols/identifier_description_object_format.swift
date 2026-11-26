// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how the text of an object's identifier relates to the object's address.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_object_format(_ r: Recorder) {
    final class Box {}
    let box = Box()
    let text = CombineIdentifier(box).description
    let pointer = Unmanaged.passUnretained(box).toOpaque()
    let address = UInt(bitPattern: pointer)
    r.record("isPointerText", text == "\(pointer)")
    r.record("isUnpaddedHex", text == "0x" + String(address, radix: 16))
    r.record("isUnpaddedUppercaseHex", text == "0x" + String(address, radix: 16, uppercase: true))
    r.record("isDecimal", text == String(address))
    r.record("hasHexPrefix", text.hasPrefix("0x"))
}
