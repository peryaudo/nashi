// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_name_extended_gray(_ r: Recorder) {
    let name = CGColorSpace.extendedGray
    let text = name as String
    let literal = text as CFString
    let first = CGColorSpace(name: name)
    let second = CGColorSpace(name: literal)
    r.record("text", text)
    r.record("cfEqual", name == literal)
    r.record("cfHashEqual", name.hashValue == literal.hashValue)
    r.record("cfSetCount", Set([name, literal]).count)
    let candidate = "kCGColorSpaceExtendedGray" as CFString
    r.record("literalMatches", candidate == name)
    r.record("literalAccepted", CGColorSpace(name: candidate) != nil)
    r.record("accepted", second != nil)
    r.record("equal", first == second)
}
