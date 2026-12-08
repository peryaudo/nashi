// SPDX-License-Identifier: Apache-2.0
// F2: an empty object written with write(toFile:atomically: false): result, size, read back.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

/// A directory of this probe under NSTemporaryDirectory(), removed first if it is there.
private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

/// The sorted names in a directory.
private func listing(_ dir: String) -> [String] {
    ((try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []).sorted()
}

/// A path inside a directory.
private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_ValueClasses_f2_write_empty_atomically_false(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_f2_write_empty_atomically_false")
      let path = inside(dir, "f")
      r.record("result", NSData().write(toFile: path, atomically: false))
      let size = (try? FileManager.default.attributesOfItem(atPath: path))?[.size] as? NSNumber
      r.record("size", size?.intValue)
      let back = NSData(contentsOfFile: path)
      r.record("read_non_nil", back != nil)
      r.record("read_length", back?.length)

    try? FileManager.default.removeItem(atPath: dir)
}
