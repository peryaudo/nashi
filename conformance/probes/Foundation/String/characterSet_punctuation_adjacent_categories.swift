// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_punctuation_adjacent_categories(_ r: Recorder) {
    func m(_ vs: [UInt32]) -> [Bool] { vs.map { CharacterSet.punctuationCharacters.contains(Unicode.Scalar($0)!) } }
    // Sm: + < = > | ~ and U+00D7 U+2212; Sc: $ U+00A2 U+20AC; Sk: ^ ` U+00A8; So: U+00A9 U+2603
    r.record("math", m([0x2B, 0x3C, 0x3D, 0x3E, 0x7C, 0x7E, 0xD7, 0x2212]))
    r.record("currency", m([0x24, 0xA2, 0x20AC]))
    r.record("modifier", m([0x5E, 0x60, 0xA8]))
    r.record("other", m([0xA9, 0x2603]))
    // Zs, Cc, Cf, Mn, Zl, Zp
    r.record("separators", m([0x20, 0xA0, 0x2028, 0x2029, 0x9, 0xAD, 0x200B, 0x301]))
    // Pc Pd Ps Pe Pi Pf Po sample
    r.record("p", m([0x5F, 0x2D, 0x28, 0x29, 0xAB, 0xBB, 0x21, 0x2E, 0x2010, 0x2018, 0x2019, 0x3001, 0x3008]))
}
