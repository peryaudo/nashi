// SPDX-License-Identifier: Apache-2.0

// The module the staged probes are compiled in, apart from the host, so that no declaration of
// a probe meets one of the host. Its own names are the three below and `registeredProbes()`.

import ProbeKit

/// What the stage gives the host. `../runner.py` writes an extension of `ProbeHostStage` into
/// the stage that states both members; a host built without a stage gets these defaults and
/// runs nothing.
public protocol ProbeHostStageSource {
    /// The token of the stage this host was built from.
    static var token: String? { get }
    /// The registration table of the staged probes.
    static var table: [RegisteredProbe] { get }
}

extension ProbeHostStageSource {
    public static var token: String? { nil }
    public static var table: [RegisteredProbe] { [] }
}

public enum ProbeHostStage: ProbeHostStageSource {}
