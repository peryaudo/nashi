// SPDX-License-Identifier: Apache-2.0
// supportsSecureCoding read directly on NSIndexPath subclasses, plain and overriding init(coder:).
import Foundation
import ProbeKit

final class SscDirectPlainSub: NSIndexPath, @unchecked Sendable {}

final class SscDirectOverrideSub: NSIndexPath, @unchecked Sendable {
    override init(indexes: UnsafePointer<Int>?, length: Int) { super.init(indexes: indexes, length: length) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

func probe_Foundation_IndexPath_ns_subclass_supports_secure_coding_direct(_ r: Recorder) {
    r.record("base", NSIndexPath.supportsSecureCoding)
    r.record("plainSub", SscDirectPlainSub.supportsSecureCoding)
    r.record("overrideSub", SscDirectOverrideSub.supportsSecureCoding)
    r.record("plainInstanceClass", type(of: SscDirectPlainSub(indexes: [1, 2], length: 2)).supportsSecureCoding)
}
