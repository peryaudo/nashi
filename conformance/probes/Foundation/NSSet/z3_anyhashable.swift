// SPDX-License-Identifier: Apache-2.0
// Z3: AnyHashable(NSNull()) == AnyHashable(NSNull()).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z3_anyhashable(_ r: Recorder) {
    r.record("equal", AnyHashable(NSNull()) == AnyHashable(NSNull()))
}
