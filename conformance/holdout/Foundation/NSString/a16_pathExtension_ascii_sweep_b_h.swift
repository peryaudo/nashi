// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a16_pathExtension_ascii_sweep_b_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var out: [String] = []
    for c in 0x20...0x7E {
        out.append(ns("b.q" + sc(c) + "z").pathExtension)
    }
    r.record("pathExtension", out)
}
