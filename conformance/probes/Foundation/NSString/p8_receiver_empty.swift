// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p8_receiver_empty(_ r: Recorder) {
    func ostr(_ s: String?) -> [String: Any] { guard let s else { return ["nil": true] }; return ["nil": false, "value": s] }
    let text: String = ""
    let bridged = text as NSString
    r.record("appendingPathExtension", ostr(bridged.appendingPathExtension("txt")))
}
