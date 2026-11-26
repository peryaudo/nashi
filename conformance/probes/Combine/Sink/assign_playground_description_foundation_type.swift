// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the playground description of an assign subscriber whose root is a class of Foundation.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sink_assign_playground_description_foundation_type(_ r: Recorder) {
    let encoder = JSONEncoder()
    let assign = Subscribers.Assign<JSONEncoder, JSONEncoder.OutputFormatting>(object: encoder, keyPath: \JSONEncoder.outputFormatting)
    r.record("text", "\(assign.playgroundDescription)")
}
