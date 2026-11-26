// SPDX-License-Identifier: Apache-2.0
// An identifier in a string interpolation uses its description.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_description_interpolation(_ r: Recorder) {
    final class Box {}
    let identifier = CombineIdentifier(Box())
    r.record("matches", "\(identifier)" == identifier.description)
    r.record("describing", String(describing: identifier) == identifier.description)
}
