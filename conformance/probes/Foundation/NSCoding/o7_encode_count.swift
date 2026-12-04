// SPDX-License-Identifier: Apache-2.0
// O7: for one object encoded under two keys of one archiver, the number of times its encode(with:)
// ran, and of init(coder:) when both keys are decoded.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

final class NSC_o7_encode_count_Counted: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var encodes = 0
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_o7_encode_count_Counted.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        NSC_o7_encode_count_Counted.encodes += 1
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_o7_encode_count(_ r: Recorder) {
    NSC_o7_encode_count_Counted.encodes = 0
    NSC_o7_encode_count_Counted.inits = 0
    let node = NSC_o7_encode_count_Counted()
    let data = keyedArchive { a in
        a.encode(node, forKey: "first")
        a.encode(node, forKey: "second")
    }
    r.record("encode_with_runs", NSC_o7_encode_count_Counted.encodes)
    let u = reader(data)
    let decoded = [u?.decodeObject(of: NSC_o7_encode_count_Counted.self, forKey: "first"), u?.decodeObject(of: NSC_o7_encode_count_Counted.self, forKey: "second")]
    r.record("decoded", decoded.map { $0 != nil })
    r.record("init_coder_runs", NSC_o7_encode_count_Counted.inits)
    r.record("all_identical", decoded.allSatisfy { $0 != nil && $0 === decoded[0] })
    NSC_o7_encode_count_Counted.encodes = 0
    NSC_o7_encode_count_Counted.inits = 0
}
