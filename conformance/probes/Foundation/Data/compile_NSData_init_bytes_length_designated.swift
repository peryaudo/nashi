// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData.init(bytes:length:) is a designated initializer, so a designated
// initializer of a subclass can chain to it with super.init(bytes:length:).
import Foundation
import ProbeKit

final class ProbeFoundationDataDesignatedSubclass: NSData {
    let tag: Int

    init(tag: Int, bytes: UnsafeRawPointer?, length: Int) {
        self.tag = tag
        super.init(bytes: bytes, length: length)
    }

    required init?(coder: NSCoder) {
        fatalError("not used by the probe")
    }
}

func probe_Foundation_Data_compile_NSData_init_bytes_length_designated(_ r: Recorder) {
    let f: (Int, UnsafeRawPointer?, Int) -> NSData = {
        ProbeFoundationDataDesignatedSubclass(tag: $0, bytes: $1, length: $2)
    }
    _ = f
    r.record("compiles", true)
}
