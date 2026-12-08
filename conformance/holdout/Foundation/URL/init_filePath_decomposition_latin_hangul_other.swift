// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_decomposition_latin_hangul_other(_ r: Recorder) {
    let directory = "/probe/q/"
    let before = ""
    let after = ".w"
    let ranges: [ClosedRange<UInt32>] = [0xC0...0x24F, 0x1E00...0x1FFF, 0xAC00...0xAD00, 0xD700...0xD7FF]
    var nfdChanged: [[Int]] = []
    var fsChanged: [[Int]] = []
    var fsDiffersFromNFD: [[Int]] = []
    var fsDiffersFromBoth: [[Int]] = []
    var unparsed: [Int] = []
    func addRun(_ runs: inout [[Int]], _ v: Int) {
        if let last = runs.last, last[1] == v - 1 {
            runs[runs.count - 1][1] = v
        } else {
            runs.append([v, v])
        }
    }
    func hexValue(_ b: UInt8) -> UInt8? {
        switch b {
        case 0x30...0x39: return b - 0x30
        case 0x41...0x46: return b - 0x41 + 10
        case 0x61...0x66: return b - 0x61 + 10
        default: return nil
        }
    }
    func decodePercent(_ s: Substring) -> [Int]? {
        let bytes = Array(s.utf8)
        var out: [UInt8] = []
        var i = 0
        while i < bytes.count {
            if bytes[i] == 0x25 {
                guard i + 2 < bytes.count, let h = hexValue(bytes[i + 1]), let l = hexValue(bytes[i + 2]) else { return nil }
                out.append(h * 16 + l)
                i += 3
            } else {
                out.append(bytes[i])
                i += 1
            }
        }
        return String(decoding: out, as: UTF8.self).unicodeScalars.map { Int($0.value) }
    }
    let head = "file://" + directory + before
    for range in ranges {
        for value in range {
            guard let scalar = Unicode.Scalar(value) else { continue }
            let v = Int(value)
            var text = ""
            text.unicodeScalars.append(scalar)
            let nfd = text.decomposedStringWithCanonicalMapping.unicodeScalars.map { Int($0.value) }
            let written = URL(filePath: directory + before + text + after, directoryHint: .notDirectory).absoluteString
            guard written.hasPrefix(head), written.hasSuffix(after), written.count >= head.count + after.count,
                  let fs = decodePercent(written.dropFirst(head.count).dropLast(after.count)) else {
                unparsed.append(v)
                continue
            }
            if nfd != [v] { addRun(&nfdChanged, v) }
            if fs != [v] { addRun(&fsChanged, v) }
            if fs != nfd {
                addRun(&fsDiffersFromNFD, v)
                if fs != [v] { fsDiffersFromBoth.append([v] + fs) }
            }
        }
    }
    r.record("ranges", ranges.map { [Int($0.lowerBound), Int($0.upperBound)] })
    r.record("nfdChanged", nfdChanged)
    r.record("fsChanged", fsChanged)
    r.record("fsDiffersFromNFD", fsDiffersFromNFD)
    r.record("fsDiffersFromBoth", fsDiffersFromBoth)
    r.record("unparsed", unparsed)
}
