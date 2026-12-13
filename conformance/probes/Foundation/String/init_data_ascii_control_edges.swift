// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_ascii_control_edges(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    func sco(_ s: String?) -> [String]? { guard let s else { return nil }; return sc(s) }
    r.record("controls", sco(String(data: Data([0x7F, 0x01, 0x00]), encoding: .ascii)))
    r.record("highFirst", sco(String(data: Data([0x80, 0x41]), encoding: .ascii)))
}
