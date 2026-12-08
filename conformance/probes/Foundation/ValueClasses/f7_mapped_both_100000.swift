// SPDX-License-Identifier: Apache-2.0
// F7: init(contentsOfFile:options: [.mappedIfSafe, .alwaysMapped]) of a file of 100000 bytes: length, first and last byte, sum.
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

func probe_Foundation_ValueClasses_f7_mapped_both_100000(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_f7_mapped_both_100000")
      let path = inside(dir, "f")
      let src = (0..<100000).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ 3) }
      _ = nsd(src).write(toFile: path, atomically: false)
      var thrown: Error? = nil
      var back: NSData? = nil
      do {
          back = try NSData(contentsOfFile: path, options: [.mappedIfSafe, .alwaysMapped])
      } catch {
          thrown = error
      }
      r.record("thrown", thrown != nil)
      if let back {
          let b = bytes(back)
          r.record("length", back.length)
          r.record("first", b.first)
          r.record("last", b.last)
          r.record("sum", b.reduce(0, +))
          r.record("equal", back.isEqual(to: Data(src)))
      }

    try? FileManager.default.removeItem(atPath: dir)
}
