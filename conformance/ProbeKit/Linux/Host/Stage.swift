// SPDX-License-Identifier: Apache-2.0

import ProbeKit

/// What the stage gives the host. `../runner.py` writes an extension of `Stage` into the stage
/// that states both members; a host built without a stage gets these defaults and runs nothing.
protocol StageSource {
    /// The token of the stage this host was built from.
    static var token: String? { get }
    /// The registration table of the staged probes.
    static var table: [RegisteredProbe] { get }
}

extension StageSource {
    static var token: String? { nil }
    static var table: [RegisteredProbe] { [] }
}

enum Stage: StageSource {}
