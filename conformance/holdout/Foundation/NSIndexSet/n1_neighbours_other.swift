// SPDX-License-Identifier: Apache-2.0
// N1: the four neighbours on {0,7,8,100}.
import Foundation
import ProbeKit

private func ix(_ s: NSIndexSet) -> [Int] {
    var a: [Int] = []
    var i = s.firstIndex
    while i != NSNotFound && a.count < 20000 { a.append(i); i = s.indexGreaterThanIndex(i) }
    return a
}
private func mk(_ a: [Int]) -> NSMutableIndexSet { let m = NSMutableIndexSet(); for i in a { m.add(i) }; return m }
private func nb(_ v: Int) -> String { v == NSNotFound ? "nf" : (v > (1 << 60) ? "nf-\(NSNotFound - v)" : String(v)) }
private func R(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }
private func rs(_ s: NSIndexSet) -> [[Int]] { var o: [[Int]] = []; s.enumerateRanges { r, _ in o.append([r.location, r.length]) }; return o }
private func norm(_ t: String) -> String {
    var out = ""; let c = Array(t); var i = 0
    while i < c.count {
        if c[i] == "0", i + 1 < c.count, c[i + 1] == "x" {
            out += "0x?"; i += 2
            while i < c.count, c[i].isHexDigit { i += 1 }
        } else { out.append(c[i]); i += 1 }
    }
    return out
}
private final class Box: @unchecked Sendable { var a: [Int] = []; let l = NSLock(); func add(_ v: Int) { l.lock(); a.append(v); l.unlock() } }
private func gi(_ s: NSIndexSet, _ maxc: Int, _ range: NSRange?) -> (n: Int, buf: [Int], range: [Int]) {
    var buf = [Int](repeating: -7, count: Swift.max(maxc, 1))
    var rg = range ?? NSRange(location: 0, length: 0)
    let n: Int = buf.withUnsafeMutableBufferPointer { p in
        if range == nil { return s.getIndexes(p.baseAddress!, maxCount: maxc, inIndexRange: nil) }
        return withUnsafeMutablePointer(to: &rg) { s.getIndexes(p.baseAddress!, maxCount: maxc, inIndexRange: $0) }
    }
    return (n, buf, [rg.location, rg.length])
}

func probe_Foundation_NSIndexSet_n1_neighbours_other(_ r: Recorder) {
    let s = mk([0, 7, 8, 100])
    let xs = [0, 1, 7, 8, 99, 100, 101]
    r.record("less", xs.map { nb(s.indexLessThanIndex($0)) })
    r.record("lessEq", xs.map { nb(s.indexLessThanOrEqual(to: $0)) })
    r.record("greaterEq", xs.map { nb(s.indexGreaterThanOrEqual(to: $0)) })
    r.record("greater", xs.map { nb(s.indexGreaterThanIndex($0)) })
}
