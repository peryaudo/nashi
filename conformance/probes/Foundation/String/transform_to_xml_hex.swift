// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_to_xml_hex(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("forward", "a\u{263A}\u{1F600}".applyingTransform(.toXMLHex, reverse: false))
    r.record("reverse", sco("&#x263A;b".applyingTransform(.toXMLHex, reverse: true)))
}
