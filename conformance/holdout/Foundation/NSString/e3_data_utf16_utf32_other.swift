// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e3_data_utf16_utf32_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let constants: [UInt] = [NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    r.record("hi", constants.map { dat(ns("Ok!").data(using: $0)) })
    r.record("face", constants.map { dat(ns("\u{1F44D}x").data(using: $0)) })
    r.record("empty", constants.map { dat(ns("").data(using: $0)) })
}
